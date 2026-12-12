'use strict';

/**
 * CricketHub Phase 3 — Marketplace & Bookings Cloud Functions.
 *
 * This file extends cricket_hub/functions/index.js (Phase 2) by adding:
 *   createBookingHold, createRazorpayOrder, verifyRazorpayPayment,
 *   razorpayWebhook, onBookingCancelled, validateBookingQR,
 *   expireStaleHolds, aggregateGroundRating, weeklyPayoutDigest,
 *   onBookingCompleted, releaseSlotsOnCancel.
 *
 * Tournaments & career stats (bottom of this file):
 *   generateTournamentFixtures, resolveKnockoutTie, onMatchUpdated.
 *
 * References:
 *   docs/CricketHub_TRD_Phase3.md
 *   docs/CricketHub_Backend_Schema_Phase3.md
 */

const crypto = require('node:crypto');
const { initializeApp } = require('firebase-admin/app');
const { FieldValue, getFirestore, Timestamp } = require('firebase-admin/firestore');
const { getMessaging } = require('firebase-admin/messaging');
const { logger } = require('firebase-functions');
const { defineSecret } = require('firebase-functions/params');
const { setGlobalOptions } = require('firebase-functions/v2');
const { HttpsError, onCall, onRequest } = require('firebase-functions/v2/https');
const {
  onDocumentCreated,
  onDocumentUpdated,
} = require('firebase-functions/v2/firestore');
const { onSchedule } = require('firebase-functions/v2/scheduler');
const {
  bookingCreatedNotification,
  buildCareerContributions,
  buildTournamentFixtures,
  buildTournamentLeaders,
  calculateStandings,
  careerStatsAfterMatch,
  isPlayableFixture,
  mergeCareerStats,
  normalizePlayerName,
  placeKnockoutWinner,
  recentMatchEntry,
  summarizeResult,
} = require('./domain');
const rules = require('./booking_domain');

const Razorpay = require('razorpay');
const jwt = require('jsonwebtoken');

setGlobalOptions({ region: 'asia-south1', maxInstances: 30 });
initializeApp();
const db = getFirestore();

// Secrets — set via `firebase functions:secrets:set`.
const RAZORPAY_KEY_ID = defineSecret('RAZORPAY_KEY_ID');
const RAZORPAY_KEY_SECRET = defineSecret('RAZORPAY_KEY_SECRET');
const RAZORPAY_WEBHOOK_SECRET = defineSecret('RAZORPAY_WEBHOOK_SECRET');
const QR_JWT_SECRET = defineSecret('QR_JWT_SECRET');

const HOLD_DURATION_MIN = 10;

// ===========================================================================
// UTILITIES
// ===========================================================================

function requireUid(request) {
  const uid = request.auth?.uid;
  if (!uid) throw new HttpsError('unauthenticated', 'Sign in to continue.');
  return uid;
}

/** Runs a pure booking rule, turning its failure into an HttpsError. */
function bookingRule(fn) {
  try {
    return fn();
  } catch (error) {
    if (error instanceof rules.BookingRuleError) {
      throw new HttpsError(error.code, error.message);
    }
    throw error;
  }
}

function slotDocRef(booking) {
  return db
    .collection(booking.kind === 'ground' ? 'grounds' : 'umpires')
    .doc(booking.resource_id)
    .collection(booking.kind === 'ground' ? 'slots' : 'availability')
    .doc(booking.date);
}

/**
 * Field updates that hand a booking's slots back. Only the slots the map
 * still assigns to this booking are freed, so a late cancellation can never
 * release a slot that has since gone to someone else.
 */
function releaseSlotUpdates(slotMap, booking, bookingId) {
  const updates = {};
  for (const key of rules.keysOwnedByBooking(slotMap, booking, bookingId)) {
    updates[`slots.${key}`] = { status: 'available' };
  }
  return updates;
}

function isoDate(d) {
  const date = d instanceof Date ? d : new Date(d);
  const y = date.getUTCFullYear();
  const m = String(date.getUTCMonth() + 1).padStart(2, '0');
  const dd = String(date.getUTCDate()).padStart(2, '0');
  return `${y}-${m}-${dd}`;
}

function parseTimeToMinutes(s) {
  const [h, m] = String(s).split(':').map((v) => parseInt(v, 10));
  if (Number.isNaN(h) || Number.isNaN(m)) {
    throw new HttpsError('invalid-argument', `Invalid time: ${s}`);
  }
  return h * 60 + m;
}

function minutesToTime(mins) {
  return `${String(Math.floor(mins / 60)).padStart(2, '0')}:${String(mins % 60).padStart(2, '0')}`;
}

function generateSlotsForGround(ground) {
  const openM = parseTimeToMinutes(ground.open_time);
  const closeM = parseTimeToMinutes(ground.close_time);
  const dur = Number(ground.slot_duration_minutes || 120);
  const slots = {};
  for (let t = openM; t + dur <= closeM; t += dur) {
    const start = minutesToTime(t);
    const end = minutesToTime(t + dur);
    slots[`${start}-${end}`] = { status: 'available' };
  }
  return slots;
}

async function sendTopicNotification(topic, title, bodyText, data) {
  try {
    await getMessaging().send({
      topic,
      notification: { title, body: bodyText },
      data: Object.fromEntries(
        Object.entries(data || {}).map(([k, v]) => [k, String(v)])
      ),
      android: {
        priority: 'high',
        notification: {
          channelId: 'crickethub_match_alerts',
          sound: 'default',
        },
      },
      apns: { payload: { aps: { sound: 'default' } } },
    });
  } catch (error) {
    logger.warn('FCM send failed', { topic, error: error.message });
  }
}

// ===========================================================================
// CALLABLE: createBookingHold
// ===========================================================================
exports.createBookingHold = onCall(
  { enforceAppCheck: false, secrets: [QR_JWT_SECRET] },
  async (request) => {
    const organizerUid = requireUid(request);
    const data = request.data || {};

    const kind = String(data.kind || '');
    if (!['ground', 'umpire'].includes(kind)) {
      throw new HttpsError('invalid-argument', 'kind must be "ground" or "umpire"');
    }
    const resourceId = String(data.resourceId || '');
    const date = String(data.date || '');
    const slotStart = String(data.slotStart || '');
    const slotEnd = String(data.slotEnd || '');
    const paymentMethod = String(data.paymentMethod || 'razorpay');
    const notes = String(data.notes || '');

    if (!resourceId || !date || !slotStart || !slotEnd) {
      throw new HttpsError('invalid-argument', 'resourceId, date, slotStart and slotEnd are required.');
    }
    if (!['razorpay', 'cod'].includes(paymentMethod)) {
      throw new HttpsError('invalid-argument', 'paymentMethod must be "razorpay" or "cod".');
    }
    // No bookings for a time that has already started (checked in IST).
    bookingRule(() => rules.assertBookableTime(date, slotStart));

    // Idempotency: if there's already a held booking for the same
    // (organizer, resource, date, slot) and the hold is still fresh,
    // return it instead of creating a new one.
    const existing = await db.collection('bookings')
      .where('organizer_uid', '==', organizerUid)
      .where('resource_id', '==', resourceId)
      .where('date', '==', date)
      .where('slot_start', '==', slotStart)
      .where('slot_end', '==', slotEnd)
      .where('status', 'in', ['held', 'pending_payment'])
      .orderBy('created_at', 'desc')
      .limit(1)
      .get();

    if (!existing.empty) {
      const doc = existing.docs[0];
      const data = doc.data();
      const holdUntil = data.hold_until?.toDate?.() ?? null;
      if (holdUntil && holdUntil > new Date() && data.organizer_uid === organizerUid) {
        return { bookingId: doc.id, held: true };
      }
    }

    const resourceRef = db
      .collection(kind === 'ground' ? 'grounds' : 'umpires')
      .doc(resourceId);
    const slotRef = resourceRef
      .collection(kind === 'ground' ? 'slots' : 'availability')
      .doc(date);

    // Atomic slot reservation via Firestore transaction.
    const result = await db.runTransaction(async (tx) => {
      const [resourceDoc, slotDoc] = await Promise.all([
        tx.get(resourceRef),
        tx.get(slotRef),
      ]);
      if (!resourceDoc.exists) {
        throw new HttpsError('not-found', kind === 'ground' ? 'Ground not found.' : 'Umpire not found.');
      }
      const resource = resourceDoc.data();
      if (resource.status !== 'active' || !resource.verified) {
        throw new HttpsError(
          'failed-precondition',
          kind === 'ground' ? 'Ground is not bookable.' : 'Umpire is not bookable.',
        );
      }

      // What is being booked and what it costs comes from the ground /
      // umpire document. The app's own numbers are only compared against it,
      // so a tampered request cannot book for ₹1 or invent a slot.
      let slotKeys;
      let durationMinutes;
      let amountPaise;
      if (kind === 'ground') {
        slotKeys = bookingRule(() => rules.expandGroundSlotKeys(resource, slotStart, slotEnd));
        durationMinutes = slotKeys.length * Number(resource.slot_duration_minutes || 120);
        amountPaise = bookingRule(() => rules.groundPricePaise(resource, date, durationMinutes));
      } else {
        const window = bookingRule(() => rules.umpireWindowFor(slotStart, slotEnd));
        slotKeys = [`${slotStart}-${slotEnd}`];
        durationMinutes = window.minutes;
        amountPaise = bookingRule(() => rules.umpirePricePaise(resource, window));
      }
      bookingRule(() => rules.assertQuotedPrice(data.amountPaise, amountPaise));
      const platformFeePaise = rules.platformFeePaise(amountPaise);
      const payoutAmountPaise = amountPaise - platformFeePaise;

      let slotMap = {};
      if (slotDoc.exists) {
        const day = slotDoc.data();
        if (day.blocked) {
          throw new HttpsError('failed-precondition', 'This date is blocked.');
        }
        slotMap = day.slots || {};
      }

      // Every slot in the range must be free - not just a combined
      // "06:00-09:00" key that never matched the stored one-hour slots.
      const now = new Date();
      for (const key of slotKeys) {
        const reason = rules.slotBlockReason(slotMap[key], organizerUid, now);
        if (reason) throw new HttpsError('aborted', reason);
      }
      if (kind === 'umpire') {
        // Umpire windows overlap (Full day covers Afternoon), so also refuse
        // a window that collides with one already taken.
        for (const [key, entry] of Object.entries(slotMap)) {
          if (slotKeys.includes(key) || !rules.rangesOverlap(key, slotKeys[0])) continue;
          const reason = rules.slotBlockReason(entry, organizerUid, now);
          if (reason) {
            throw new HttpsError('aborted', 'The umpire is already taken for part of this window.');
          }
        }
      }

      const bookingRef = db.collection('bookings').doc();
      const holdUntil = Timestamp.fromDate(
        new Date(Date.now() + HOLD_DURATION_MIN * 60_000),
      );

      // COD money changes hands at the ground, so the slot is committed the
      // moment the booking is created — not a 10-minute hold. A plain 'held'
      // entry would be reclaimed by expireStaleHolds while the booking is
      // still alive, letting someone else book the same window.
      const newEntry = paymentMethod === 'cod'
        ? { status: 'booked', booking_id: bookingRef.id }
        : {
            status: 'held',
            held_by: organizerUid,
            held_until: holdUntil,
            booking_id: bookingRef.id,
          };
      const lockedSlots = Object.fromEntries(slotKeys.map((key) => [key, newEntry]));

      if (!slotDoc.exists) {
        // First booking for this date — create the day's slot map.
        const generated = kind === 'ground' ? generateSlotsForGround(resource) : {};
        tx.create(slotRef, {
          date,
          slots: { ...generated, ...lockedSlots },
          blocked: false,
          ...(kind === 'ground' ? { generated_at: FieldValue.serverTimestamp() } : {}),
          updated_at: FieldValue.serverTimestamp(),
        });
      } else {
        const updates = { updated_at: FieldValue.serverTimestamp() };
        for (const key of slotKeys) updates[`slots.${key}`] = newEntry;
        tx.update(slotRef, updates);
      }

      const qrToken = jwt.sign(
        {
          booking_id: bookingRef.id,
          resource_id: resourceId,
          organizer_uid: organizerUid,
          date,
          slot_start: slotStart,
          slot_end: slotEnd,
        },
        QR_JWT_SECRET.value(),
        { algorithm: 'HS256', expiresIn: '24h' }
      );

      tx.create(bookingRef, {
        kind,
        resource_id: resourceId,
        resource_name: String(resource.name || resource.display_name || data.resourceName || 'Ground'),
        organizer_uid: organizerUid,
        organizer_name: String(data.organizerName || ''),
        // The counterparty is whoever owns the resource - never a uid the
        // caller supplied.
        counterparty_uid: kind === 'ground'
          ? String(resource.owner_uid || '')
          : String(resource.user_uid || resourceId),
        counterparty_name: String(data.counterpartyName || ''),
        date,
        slot_start: slotStart,
        slot_end: slotEnd,
        slot_keys: slotKeys,
        duration_minutes: durationMinutes,
        amount_paise: amountPaise,
        platform_fee_paise: platformFeePaise,
        payout_amount_paise: payoutAmountPaise,
        payment_method: paymentMethod,
        payment_status: 'pending',
        status: paymentMethod === 'cod' ? 'pending_payment' : 'held',
        ...(paymentMethod === 'cod' ? {} : { hold_until: holdUntil }),
        qr_token: qrToken,
        notes: notes.slice(0, 500),
        refund_amount_paise: 0,
        refund_status: 'none',
        created_at: FieldValue.serverTimestamp(),
        updated_at: FieldValue.serverTimestamp(),
      });

      tx.create(bookingRef.collection('audit').doc(), {
        actor_uid: organizerUid,
        action: 'hold_created',
        from_status: null,
        to_status: paymentMethod === 'cod' ? 'pending_payment' : 'held',
        ts: FieldValue.serverTimestamp(),
      });

      return { bookingId: bookingRef.id, amountPaise };
    });

    return { bookingId: result.bookingId, amountPaise: result.amountPaise, held: false };
  },
);

// ===========================================================================
// CALLABLE: createRazorpayOrder
// ===========================================================================
exports.createRazorpayOrder = onCall(
  { enforceAppCheck: false, secrets: [RAZORPAY_KEY_ID, RAZORPAY_KEY_SECRET] },
  async (request) => {
    const uid = requireUid(request);
    const bookingId = String(request.data?.bookingId || '');
    if (!bookingId) throw new HttpsError('invalid-argument', 'bookingId is required.');

    const bookingRef = db.collection('bookings').doc(bookingId);
    const bookingDoc = await bookingRef.get();
    if (!bookingDoc.exists) throw new HttpsError('not-found', 'Booking not found.');
    const booking = bookingDoc.data();
    if (booking.organizer_uid !== uid) {
      throw new HttpsError('permission-denied', 'Only the booking organizer can pay.');
    }
    if (booking.status !== 'held') {
      throw new HttpsError('failed-precondition', `Booking is ${booking.status}, not in 'held' state.`);
    }
    // After the 10-minute hold the slot may already belong to someone else.
    const holdUntil = booking.hold_until?.toDate?.() ?? null;
    if (holdUntil && holdUntil <= new Date()) {
      throw new HttpsError('failed-precondition', 'Your hold on this slot has expired. Please pick the slot again.');
    }

    const razorpay = new Razorpay({
      key_id: RAZORPAY_KEY_ID.value(),
      key_secret: RAZORPAY_KEY_SECRET.value(),
    });

    const order = await razorpay.orders.create({
      amount: booking.amount_paise,
      currency: 'INR',
      receipt: bookingId,
      notes: {
        booking_id: bookingId,
        kind: booking.kind,
        resource_id: booking.resource_id,
      },
    });

    await bookingRef.update({
      razorpay_order_id: order.id,
      updated_at: FieldValue.serverTimestamp(),
    });

    return {
      orderId: order.id,
      amountInPaise: order.amount,
      currency: order.currency,
      razorpayKeyId: RAZORPAY_KEY_ID.value(),
    };
  },
);

// ===========================================================================
// CALLABLE: verifyRazorpayPayment
// ===========================================================================
exports.verifyRazorpayPayment = onCall(
  { enforceAppCheck: false, secrets: [RAZORPAY_KEY_SECRET] },
  async (request) => {
    const uid = requireUid(request);
    const { bookingId, razorpayPaymentId, razorpayOrderId, razorpaySignature } = request.data || {};
    if (!bookingId || !razorpayPaymentId || !razorpayOrderId || !razorpaySignature) {
      throw new HttpsError('invalid-argument', 'Missing required Razorpay fields.');
    }

    // 1. Server-side HMAC signature verification.
    const expected = crypto
      .createHmac('sha256', RAZORPAY_KEY_SECRET.value())
      .update(`${razorpayOrderId}|${razorpayPaymentId}`)
      .digest('hex');

    if (expected !== razorpaySignature) {
      logger.error('Razorpay signature mismatch', { bookingId });
      throw new HttpsError('permission-denied', 'Invalid payment signature.');
    }

    const bookingRef = db.collection('bookings').doc(bookingId);
    const summary = await db.runTransaction(async (tx) => {
      const snap = await tx.get(bookingRef);
      if (!snap.exists) throw new HttpsError('not-found', 'Booking not found.');
      const b = snap.data();
      if (b.organizer_uid !== uid) {
        throw new HttpsError('permission-denied', 'Not your booking.');
      }
      if (b.status !== 'held') {
        return { ok: true, alreadyFinal: true, booking: b };
      }

      tx.update(bookingRef, {
        razorpay_payment_id: razorpayPaymentId,
        payment_status: 'authorized',
        status: 'confirmed',
        confirmed_at: FieldValue.serverTimestamp(),
        updated_at: FieldValue.serverTimestamp(),
      });

      const slotUpdates = { updated_at: FieldValue.serverTimestamp() };
      for (const key of rules.slotKeysForBooking(b)) {
        slotUpdates[`slots.${key}`] = { status: 'booked', booking_id: bookingId };
      }
      tx.update(slotDocRef(b), slotUpdates);

      tx.create(bookingRef.collection('audit').doc(), {
        actor_uid: uid,
        action: 'payment_verified',
        from_status: 'held',
        to_status: 'confirmed',
        ts: FieldValue.serverTimestamp(),
      });

      return { ok: true, alreadyFinal: false, booking: b };
    });

    if (!summary.alreadyFinal) {
      const topic = `bookings_${bookingId}`;
      await sendTopicNotification(
        topic,
        'New booking',
        `Booking confirmed for ${summary.booking.date} at ${summary.booking.slot_start}.`,
        { type: 'booking_confirmed', bookingId }
      );

      const counterRef = db
        .collection(summary.booking.kind === 'ground' ? 'grounds' : 'umpires')
        .doc(summary.booking.resource_id);
      await counterRef.set(
        {
          booking_count: FieldValue.increment(1),
          ground_stats: {
            total_bookings: FieldValue.increment(1),
            total_revenue_paise: FieldValue.increment(summary.booking.amount_paise),
            last_booked_at: FieldValue.serverTimestamp(),
          },
        },
        { merge: true }
      );

      await db
        .collection('users')
        .doc(summary.booking.organizer_uid)
        .collection('bookings')
        .doc(bookingId)
        .set({
          booking_id: bookingId,
          kind: summary.booking.kind,
          resource_id: summary.booking.resource_id,
          resource_name: summary.booking.resource_name,
          status: 'confirmed',
          date: summary.booking.date,
          slot_start: summary.booking.slot_start,
          slot_end: summary.booking.slot_end,
          amount_paise: summary.booking.amount_paise,
          saved_at: FieldValue.serverTimestamp(),
        });
    }

    return { verified: true, bookingId };
  },
);

// ===========================================================================
// HTTP: razorpayWebhook
// ===========================================================================
exports.razorpayWebhook = onRequest(
  { region: 'asia-south1', cors: false, secrets: [RAZORPAY_WEBHOOK_SECRET] },
  async (req, res) => {
    if (req.method !== 'POST') {
      res.status(405).send('Method Not Allowed');
      return;
    }

    const signature = req.headers['x-razorpay-signature'];
    const body = JSON.stringify(req.body);
    const expected = crypto
      .createHmac('sha256', RAZORPAY_WEBHOOK_SECRET.value())
      .update(body)
      .digest('hex');

    if (signature !== expected) {
      logger.error('Invalid webhook signature');
      res.status(400).send('Invalid signature');
      return;
    }

    const event = req.body?.event;
    const eventId = req.body?.id || `${event}_${Date.now()}`;
    const eventRef = db.collection('razorpay_events').doc(eventId);
    const existing = await eventRef.get();
    if (existing.exists) {
      res.status(200).json({ received: true, deduped: true });
      return;
    }

    await eventRef.set({
      event_type: event,
      payload: req.body,
      received_at: FieldValue.serverTimestamp(),
      processed: false,
    });

    try {
      const payment = req.body?.payload?.payment?.entity;
      const orderId = payment?.order_id;
      const paymentId = payment?.id;

      if (event === 'payment.captured' && orderId && paymentId) {
        const snap = await db.collection('bookings')
          .where('razorpay_order_id', '==', orderId)
          .limit(1)
          .get();
        if (!snap.empty) {
          await snap.docs[0].ref.update({
            razorpay_payment_id: paymentId,
            payment_status: 'captured',
            updated_at: FieldValue.serverTimestamp(),
          });
        }
      } else if (event === 'payment.failed' && orderId) {
        const snap = await db.collection('bookings')
          .where('razorpay_order_id', '==', orderId)
          .limit(1)
          .get();
        if (!snap.empty) {
          const bookingRef = snap.docs[0].ref;
          await db.runTransaction(async (tx) => {
            const bookingSnap = await tx.get(bookingRef);
            const b = bookingSnap.data();
            // A failed attempt must not undo a booking that was paid for on a
            // retry, or one that is already closed.
            if (!b || b.status !== 'held') return;
            const slotRef = slotDocRef(b);
            const slotSnap = await tx.get(slotRef);
            tx.update(bookingRef, {
              payment_status: 'failed',
              status: 'cancelled',
              cancellation_reason: 'payment_failed',
              updated_at: FieldValue.serverTimestamp(),
            });
            const released = releaseSlotUpdates(slotSnap.data()?.slots, b, bookingRef.id);
            if (Object.keys(released).length > 0) {
              tx.update(slotRef, { ...released, updated_at: FieldValue.serverTimestamp() });
            }
          });
        }
      } else if (event === 'refund.processed' && paymentId) {
        const refund = req.body?.payload?.refund?.entity;
        const refundId = refund?.id;
        const snap = await db.collection('bookings')
          .where('razorpay_payment_id', '==', paymentId)
          .limit(1)
          .get();
        if (!snap.empty) {
          await snap.docs[0].ref.update({
            refund_status: 'processed',
            refund_id: refundId,
            updated_at: FieldValue.serverTimestamp(),
          });
        }
      }

      await eventRef.update({
        processed: true,
        processed_at: FieldValue.serverTimestamp(),
      });
      res.status(200).json({ received: true });
    } catch (error) {
      logger.error('Webhook processing error', { event, error: error.message });
      res.status(500).json({ received: false, error: error.message });
    }
  },
);

// ===========================================================================
// CALLABLE: onBookingCancelled
// ===========================================================================
exports.onBookingCancelled = onCall(
  { enforceAppCheck: false, secrets: [RAZORPAY_KEY_ID, RAZORPAY_KEY_SECRET] },
  async (request) => {
    const uid = requireUid(request);
    const bookingId = String(request.data?.bookingId || '');
    const reason = String(request.data?.reason || 'user_requested');
    if (!bookingId) throw new HttpsError('invalid-argument', 'bookingId is required.');

    const bookingRef = db.collection('bookings').doc(bookingId);
    const result = await db.runTransaction(async (tx) => {
      const snap = await tx.get(bookingRef);
      if (!snap.exists) throw new HttpsError('not-found', 'Booking not found.');
      const b = snap.data();
      if (b.organizer_uid !== uid) {
        throw new HttpsError('permission-denied', 'Not your booking.');
      }
      if (['cancelled', 'completed', 'no_show'].includes(b.status)) {
        return { ok: true, alreadyCancelled: true, booking: b, refundAmountPaise: 0 };
      }
      const slotRef = slotDocRef(b);
      const slotSnap = await tx.get(slotRef);

      // Refund policy: >=24h = 100%, 12-24h = 50%, <12h = 0% - and only for
      // money that was actually collected online. A cash booking that was
      // never paid has nothing to refund.
      const refundAmountPaise = rules.refundAmountPaise(b);

      tx.update(bookingRef, {
        status: 'cancelled',
        cancelled_at: FieldValue.serverTimestamp(),
        cancellation_reason: reason,
        refund_amount_paise: refundAmountPaise,
        refund_status: refundAmountPaise > 0 ? 'requested' : 'none',
        updated_at: FieldValue.serverTimestamp(),
      });

      tx.create(bookingRef.collection('audit').doc(), {
        actor_uid: uid,
        action: 'cancelled',
        from_status: b.status,
        to_status: 'cancelled',
        refund_amount_paise: refundAmountPaise,
        ts: FieldValue.serverTimestamp(),
      });

      const released = releaseSlotUpdates(slotSnap.data()?.slots, b, bookingId);
      if (Object.keys(released).length > 0) {
        tx.update(slotRef, { ...released, updated_at: FieldValue.serverTimestamp() });
      }

      return { ok: true, alreadyCancelled: false, booking: b, refundAmountPaise };
    });

    if (!result.alreadyCancelled && result.refundAmountPaise > 0) {
      try {
        const razorpay = new Razorpay({
          key_id: RAZORPAY_KEY_ID.value(),
          key_secret: RAZORPAY_KEY_SECRET.value(),
        });
        const refund = await razorpay.payments.refund(
          result.booking.razorpay_payment_id,
          {
            amount: result.refundAmountPaise,
            speed: 'optimum',
          }
        );
        await bookingRef.update({
          refund_status: 'processed',
          refund_id: refund.id,
          updated_at: FieldValue.serverTimestamp(),
        });
      } catch (error) {
        logger.error('Razorpay refund failed', { bookingId, error: error.message });
        await bookingRef.update({
          refund_status: 'failed',
          updated_at: FieldValue.serverTimestamp(),
        });
      }
    }

    return { cancelled: true, refundAmountPaise: result.refundAmountPaise || 0 };
  },
);

// ===========================================================================
// CALLABLE: validateBookingQR
// ===========================================================================
exports.validateBookingQR = onCall(
  { enforceAppCheck: false, secrets: [QR_JWT_SECRET] },
  async (request) => {
    const uid = requireUid(request);
    const token = String(request.data?.qrToken || '');
    if (!token) throw new HttpsError('invalid-argument', 'qrToken is required.');

    let decoded;
    try {
      decoded = jwt.verify(token, QR_JWT_SECRET.value(), { algorithms: ['HS256'] });
    } catch (e) {
      throw new HttpsError('permission-denied', 'Invalid or expired QR.');
    }

    const bookingRef = db.collection('bookings').doc(decoded.booking_id);
    const snap = await bookingRef.get();
    if (!snap.exists) throw new HttpsError('not-found', 'Booking not found.');
    const b = snap.data();
    if (b.counterparty_uid !== uid) {
      throw new HttpsError('permission-denied', 'You are not the counterparty for this booking.');
    }
    if (b.status !== 'confirmed') {
      throw new HttpsError('failed-precondition', `Booking is ${b.status}.`);
    }

    return {
      valid: true,
      booking: {
        id: b.resource_id,
        name: b.resource_name,
        date: b.date,
        slot_start: b.slot_start,
        slot_end: b.slot_end,
        organizer_name: b.organizer_name,
      },
    };
  },
);

// ===========================================================================
// SCHEDULE: expireStaleHolds (every 5 minutes)
// ===========================================================================
exports.expireStaleHolds = onSchedule(
  { schedule: 'every 5 minutes', region: 'asia-south1', timeZone: 'Asia/Kolkata' },
  async () => {
    const now = new Date();
    let released = 0;

    const days = [];
    for (let i = -1; i < 7; i += 1) {
      const d = new Date(now);
      d.setUTCDate(d.getUTCDate() + i);
      days.push(isoDate(d));
    }

    const groundsSnapshot = await db.collection('grounds').get();
    for (const groundDoc of groundsSnapshot.docs) {
      for (const date of days) {
        const slotRef = groundDoc.ref.collection('slots').doc(date);
        const slotDoc = await slotRef.get();
        if (!slotDoc.exists) continue;
        const data = slotDoc.data();
        const slots = data.slots || {};
        const updates = {};
        const expiredBookingIds = new Set();
        for (const [key, entry] of Object.entries(slots)) {
          if (entry?.status === 'held' && entry.held_until?.toDate?.() < now) {
            updates[`slots.${key}.status`] = 'available';
            updates[`slots.${key}.held_by`] = FieldValue.delete();
            updates[`slots.${key}.held_until`] = FieldValue.delete();
            updates[`slots.${key}.booking_id`] = FieldValue.delete();
            if (entry.booking_id) expiredBookingIds.add(entry.booking_id);
            released += 1;
          }
        }
        if (Object.keys(updates).length > 0) {
          await slotRef.update({ ...updates, updated_at: FieldValue.serverTimestamp() });
        }
        // The booking behind an expired hold was never paid. Close it so it
        // does not sit in "My bookings" as "waiting for payment" forever.
        for (const bookingId of expiredBookingIds) {
          const bookingRef = db.collection('bookings').doc(bookingId);
          await db.runTransaction(async (tx) => {
            const snap = await tx.get(bookingRef);
            if (!snap.exists || snap.data().status !== 'held') return;
            tx.update(bookingRef, {
              status: 'cancelled',
              cancellation_reason: 'hold_expired',
              cancelled_at: FieldValue.serverTimestamp(),
              updated_at: FieldValue.serverTimestamp(),
            });
          });
        }
      }
    }

    logger.info(`expireStaleHolds: released ${released} stale slots`);
    return { released };
  },
);

// ===========================================================================
// FIRESTORE: aggregateGroundRating
// ===========================================================================
exports.aggregateGroundRating = onDocumentCreated(
  { document: 'ground_reviews/{reviewId}', region: 'asia-south1' },
  async (event) => {
    const review = event.data?.data();
    if (!review?.ground_id) return;
    const groundId = review.ground_id;

    const reviews = await db.collection('ground_reviews')
      .where('ground_id', '==', groundId)
      .get();
    if (reviews.empty) return;

    const total = reviews.docs.reduce((sum, doc) => sum + (doc.data().rating || 0), 0);
    const avg = total / reviews.size;

    await db.collection('grounds').doc(groundId).update({
      avg_rating: avg,
      review_count: reviews.size,
      updated_at: FieldValue.serverTimestamp(),
    });
  },
);

// ===========================================================================
// SCHEDULE: weeklyPayoutDigest (Monday 09:00 IST)
// ===========================================================================
exports.weeklyPayoutDigest = onSchedule(
  { schedule: '0 9 * * 1', region: 'asia-south1', timeZone: 'Asia/Kolkata' },
  async () => {
    const now = new Date();
    const dayOfWeek = now.getUTCDay();
    const monday = new Date(now);
    const offset = (dayOfWeek + 6) % 7;
    monday.setUTCDate(monday.getUTCDate() - offset);
    monday.setUTCHours(0, 0, 0, 0);
    const weekStartIso = isoDate(monday);

    const lastWeekStart = new Date(monday);
    lastWeekStart.setUTCDate(lastWeekStart.getUTCDate() - 7);

    const bookings = await db.collection('bookings')
      .where('status', '==', 'confirmed')
      .where('confirmed_at', '>=', Timestamp.fromDate(lastWeekStart))
      .where('confirmed_at', '<', Timestamp.fromDate(monday))
      .get();

    const ledger = {};
    bookings.docs.forEach((doc) => {
      const b = doc.data();
      if (!b.counterparty_uid) return;
      if (!ledger[b.counterparty_uid]) {
        ledger[b.counterparty_uid] = {
          booking_count: 0,
          gross: 0,
          fee: 0,
          net: 0,
          ids: [],
        };
      }
      ledger[b.counterparty_uid].booking_count += 1;
      ledger[b.counterparty_uid].gross += b.amount_paise || 0;
      ledger[b.counterparty_uid].fee += b.platform_fee_paise || 0;
      ledger[b.counterparty_uid].net += b.payout_amount_paise || 0;
      ledger[b.counterparty_uid].ids.push(b.id);
    });

    const batch = db.batch();
    for (const [ownerUid, data] of Object.entries(ledger)) {
      const ref = db
        .collection('payout_ledger')
        .doc(ownerUid)
        .collection('weeks')
        .doc(weekStartIso);
      batch.set(
        ref,
        {
          owner_uid: ownerUid,
          week_start: weekStartIso,
          booking_count: data.booking_count,
          gross_amount_paise: data.gross,
          platform_fee_paise: data.fee,
          net_payout_paise: data.net,
          bookings: data.ids,
          settlement_status: 'pending',
          created_at: FieldValue.serverTimestamp(),
        },
        { merge: true }
      );
    }
    await batch.commit();

    logger.info(`weeklyPayoutDigest: wrote ${Object.keys(ledger).length} payout entries`);
  },
);

// ===========================================================================
// FIRESTORE: onBookingCompleted (review prompt)
// ===========================================================================
// ===========================================================================
// TRIGGER: onBookingCreated — tell the owner / umpire about a new booking
//
// App Flow 7 step 8: "FCM also sent to ground owner: 'New booking on {date}'".
// The app subscribes to the `user_<uid>` topic after sign-in
// (NotificationService.syncUserTopic), so no device tokens are stored.
// ===========================================================================
exports.onBookingCreated = onDocumentCreated(
  { document: 'bookings/{bookingId}', region: 'asia-south1' },
  async (event) => {
    const booking = event.data?.data();
    if (!booking) return;
    const payload = bookingCreatedNotification(event.params.bookingId, booking);
    if (!payload) return;
    await sendTopicNotification(
      payload.topic,
      payload.title,
      payload.body,
      payload.data
    );
  },
);

exports.onBookingCompleted = onDocumentUpdated(
  { document: 'bookings/{bookingId}', region: 'asia-south1' },
  async (event) => {
    const before = event.data?.before.data();
    const after = event.data?.after.data();
    if (!before || !after) return;
    if (after.status === 'completed' && before.status !== 'completed') {
      const bookingId = event.params.bookingId;
      await sendTopicNotification(
        `bookings_${bookingId}`,
        'Rate your experience',
        'How was the ground? Leave a review to help the community.',
        { type: 'review_prompt', bookingId }
      );
    }
  },
);

// ===========================================================================
// FIRESTORE: releaseSlotsOnCancel
//
// An umpire declining a request flips the booking to `cancelled` straight
// from the app (firestore.rules allow exactly that write), which never went
// through `onBookingCancelled` - so the window stayed locked for everyone
// else. Whatever path cancels a booking, its slots are handed back here.
// ===========================================================================
exports.releaseSlotsOnCancel = onDocumentUpdated(
  { document: 'bookings/{bookingId}', region: 'asia-south1' },
  async (event) => {
    const before = event.data?.before.data();
    const after = event.data?.after.data();
    if (!before || !after) return;
    if (after.status !== 'cancelled' || before.status === 'cancelled') return;
    if (!after.resource_id || !after.date) return;

    const bookingId = event.params.bookingId;
    const slotRef = slotDocRef(after);
    await db.runTransaction(async (tx) => {
      const slotSnap = await tx.get(slotRef);
      if (!slotSnap.exists) return;
      const updates = releaseSlotUpdates(slotSnap.data().slots || {}, after, bookingId);
      if (Object.keys(updates).length === 0) return;
      tx.update(slotRef, { ...updates, updated_at: FieldValue.serverTimestamp() });
    });
  },
);

// ===========================================================================
// TOURNAMENTS & CAREER STATS
//
// Fixtures, tournament matches, points tables, leaderboards and career stats
// are server-owned (see firestore.rules). The scorer only ever writes the
// match document; everything else is derived from it here.
// ===========================================================================

const BATCH_LIMIT = 400;

function isFinishedMatch(status) {
  return status === 'completed' || status === 'abandoned';
}

function tournamentMatchDoc(tournamentId, tournament, fixture, scorerName) {
  return {
    status: 'scheduled',
    team_a_id: fixture.team_a_id,
    team_b_id: fixture.team_b_id,
    team_a_name: fixture.team_a_name,
    team_b_name: fixture.team_b_name,
    total_overs: Number(tournament.total_overs || 20),
    // The organizer scores tournament matches.
    scorer_uid: tournament.admin_uid,
    scorer_name: scorerName,
    tournament_admin_uid: tournament.admin_uid,
    tournament_id: tournamentId,
    fixture_id: fixture.id,
    stage: fixture.round_name,
    round_number: fixture.round_number,
    fixture_number: fixture.fixture_number,
    scheduled_at: null,
    innings: [],
    current_innings_number: 1,
    current_runs: 0,
    current_wickets: 0,
    legal_balls: 0,
    created_at: FieldValue.serverTimestamp(),
  };
}

function tournamentMatchId(tournamentId, fixtureId) {
  return `${tournamentId}_${fixtureId}`;
}

/**
 * Sends the winner of a knockout fixture into the next round and, once both
 * teams of that fixture are known, creates its match. `fixtures` is the
 * id -> data map already read in this transaction and is kept up to date.
 */
function advanceKnockoutWinner(tx, tournamentRef, tournament, fixtures, fixture, winner, scorerName) {
  const nextId = fixture.next_fixture_id;
  if (!nextId || !fixtures.has(nextId)) return;
  const next = fixtures.get(nextId);
  const update = placeKnockoutWinner(next, fixture.winner_slot, winner);
  const merged = { ...next, ...update, id: nextId };
  if (update.status === 'scheduled') {
    update.match_id = tournamentMatchId(tournamentRef.id, nextId);
    merged.match_id = update.match_id;
    tx.set(
      db.collection('matches').doc(update.match_id),
      tournamentMatchDoc(tournamentRef.id, tournament, merged, scorerName),
    );
  }
  tx.update(tournamentRef.collection('fixtures').doc(nextId), {
    ...update,
    updated_at: FieldValue.serverTimestamp(),
  });
  fixtures.set(nextId, merged);
}

function tournamentStatusFor(fixtures) {
  const playable = [...fixtures.values()].filter(isPlayableFixture);
  return playable.length > 0 && playable.every((fixture) => fixture.status === 'completed')
    ? 'completed'
    : 'ongoing';
}

// ===========================================================================
// CALLABLE: generateTournamentFixtures
// ===========================================================================
exports.generateTournamentFixtures = onCall(
  { enforceAppCheck: false },
  async (request) => {
    const uid = requireUid(request);
    const tournamentId = String(request.data?.tournamentId || '');
    if (!tournamentId) {
      throw new HttpsError('invalid-argument', 'tournamentId is required.');
    }
    const tournamentRef = db.collection('tournaments').doc(tournamentId);

    // Claim the job first so two taps cannot build two schedules.
    const tournament = await db.runTransaction(async (tx) => {
      const snap = await tx.get(tournamentRef);
      if (!snap.exists) throw new HttpsError('not-found', 'Tournament not found.');
      const data = snap.data();
      if (data.admin_uid !== uid) {
        throw new HttpsError('permission-denied', 'Only the organizer can generate fixtures.');
      }
      if (!['not_generated', 'failed'].includes(data.fixture_generation_status || 'not_generated')) {
        throw new HttpsError('failed-precondition', 'Fixtures have already been generated.');
      }
      if (!Array.isArray(data.teams) || data.teams.length < 2) {
        throw new HttpsError('failed-precondition', 'Add at least two teams first.');
      }
      tx.update(tournamentRef, {
        fixture_generation_status: 'generating',
        updated_at: FieldValue.serverTimestamp(),
      });
      return data;
    });

    try {
      const plan = buildTournamentFixtures(tournament.format, tournament.teams);
      const adminDoc = await db.collection('users').doc(uid).get();
      const scorerName = String(adminDoc.data()?.display_name || '');

      const writes = [];
      for (const fixture of plan.fixtures) {
        const { id, ...fields } = fixture;
        const matchId = fixture.status === 'scheduled' ? tournamentMatchId(tournamentId, id) : '';
        writes.push([tournamentRef.collection('fixtures').doc(id), {
          ...fields,
          tournament_id: tournamentId,
          match_id: matchId,
          result_text: null,
          scheduled_at: null,
          created_at: FieldValue.serverTimestamp(),
          updated_at: FieldValue.serverTimestamp(),
        }]);
        if (matchId) {
          writes.push([
            db.collection('matches').doc(matchId),
            tournamentMatchDoc(tournamentId, tournament, fixture, scorerName),
          ]);
        }
      }
      for (let i = 0; i < writes.length; i += BATCH_LIMIT) {
        const batch = db.batch();
        for (const [ref, data] of writes.slice(i, i + BATCH_LIMIT)) batch.set(ref, data);
        await batch.commit();
      }

      const fixtureCount = plan.fixtures.filter(isPlayableFixture).length;
      await tournamentRef.update({
        fixture_generation_status: 'generated',
        fixture_count: fixtureCount,
        round_count: plan.roundCount,
        status: 'upcoming',
        points_table: calculateStandings(tournament.teams, [], tournament.points_config),
        leaderboards: { orange_cap: [], purple_cap: [] },
        updated_at: FieldValue.serverTimestamp(),
      });
      return { fixtureCount, roundCount: plan.roundCount };
    } catch (error) {
      logger.error('generateTournamentFixtures failed', { tournamentId, error: String(error) });
      // 'failed' lets the organizer fix the teams and try again.
      await tournamentRef.update({
        fixture_generation_status: 'failed',
        updated_at: FieldValue.serverTimestamp(),
      }).catch(() => {});
      if (error instanceof HttpsError) throw error;
      throw new HttpsError('failed-precondition', String(error?.message || 'Could not generate fixtures.'));
    }
  },
);

// ===========================================================================
// CALLABLE: resolveKnockoutTie
// A tied or abandoned knockout match has no winner to send forward, so the
// organizer picks who advances (super over, bowl-out, toss...).
// ===========================================================================
exports.resolveKnockoutTie = onCall(
  { enforceAppCheck: false },
  async (request) => {
    const uid = requireUid(request);
    const tournamentId = String(request.data?.tournamentId || '');
    const fixtureId = String(request.data?.fixtureId || '');
    const winnerTeamId = String(request.data?.winnerTeamId || '');
    if (!tournamentId || !fixtureId || !winnerTeamId) {
      throw new HttpsError('invalid-argument', 'tournamentId, fixtureId and winnerTeamId are required.');
    }
    const tournamentRef = db.collection('tournaments').doc(tournamentId);
    const adminDoc = await db.collection('users').doc(uid).get();

    await db.runTransaction(async (tx) => {
      const [tournamentSnap, fixturesSnap] = await Promise.all([
        tx.get(tournamentRef),
        tx.get(tournamentRef.collection('fixtures')),
      ]);
      if (!tournamentSnap.exists) throw new HttpsError('not-found', 'Tournament not found.');
      const tournament = tournamentSnap.data();
      if (tournament.admin_uid !== uid) {
        throw new HttpsError('permission-denied', 'Only the organizer can resolve a tie.');
      }
      const fixtures = new Map(fixturesSnap.docs.map((doc) => [doc.id, { ...doc.data(), id: doc.id }]));
      const fixture = fixtures.get(fixtureId);
      if (!fixture) throw new HttpsError('not-found', 'Fixture not found.');
      if (fixture.status !== 'needs_tiebreak') {
        throw new HttpsError('failed-precondition', 'This fixture does not need a tie-break.');
      }
      if (![fixture.team_a_id, fixture.team_b_id].includes(winnerTeamId)) {
        throw new HttpsError('invalid-argument', 'The winner must be one of the two teams.');
      }
      const winnerName = winnerTeamId === fixture.team_a_id ? fixture.team_a_name : fixture.team_b_name;
      const resolved = {
        status: 'completed',
        winner_team_id: winnerTeamId,
        winner_team_name: winnerName,
        result_text: `${fixture.result_text || 'No result'} · ${winnerName} advances on tie-break`,
      };
      tx.update(tournamentRef.collection('fixtures').doc(fixtureId), {
        ...resolved,
        updated_at: FieldValue.serverTimestamp(),
      });
      fixtures.set(fixtureId, { ...fixture, ...resolved });

      advanceKnockoutWinner(
        tx, tournamentRef, tournament, fixtures, fixture,
        { id: winnerTeamId, name: winnerName },
        String(adminDoc.data()?.display_name || ''),
      );
      tx.update(tournamentRef, {
        status: tournamentStatusFor(fixtures),
        updated_at: FieldValue.serverTimestamp(),
      });
    });
    return { ok: true };
  },
);

/** A tournament match went live: reflect it on the fixture and tournament. */
async function markFixtureLive(match) {
  if (!match.tournament_id || !match.fixture_id) return;
  const tournamentRef = db.collection('tournaments').doc(match.tournament_id);
  const fixtureRef = tournamentRef.collection('fixtures').doc(match.fixture_id);
  await db.runTransaction(async (tx) => {
    const [tournamentSnap, fixtureSnap] = await Promise.all([tx.get(tournamentRef), tx.get(fixtureRef)]);
    if (!tournamentSnap.exists || !fixtureSnap.exists) return;
    if (fixtureSnap.data().status === 'scheduled') {
      tx.update(fixtureRef, { status: 'live', updated_at: FieldValue.serverTimestamp() });
    }
    if (['draft', 'upcoming'].includes(tournamentSnap.data().status)) {
      tx.update(tournamentRef, { status: 'ongoing', updated_at: FieldValue.serverTimestamp() });
    }
  });
}

/**
 * Adds a finished match to the career stats of everyone who played in it.
 *
 * A scorecard only has names. A row is credited to an account when the app
 * linked it (`player_uid`, the scorer's own name) or when the name is the
 * team admin's own profile name. Everyone else is kept per team + name in
 * `player_stats`, so nothing is lost - it just is not on an account yet.
 * Matching names across all users would hand one "Rahul" another's runs.
 */
async function applyCareerStats(matchId) {
  const matchRef = db.collection('matches').doc(matchId);
  const first = (await matchRef.get()).data();
  if (!first || first.stats_applied === true) return;

  // team id -> { uid, nameKey } of the team admin.
  const admins = {};
  for (const teamId of [first.team_a_id, first.team_b_id].filter(Boolean)) {
    const team = (await db.collection('teams').doc(String(teamId)).get()).data();
    if (!team?.admin_uid) continue;
    const user = (await db.collection('users').doc(String(team.admin_uid)).get()).data();
    const nameKey = normalizePlayerName(user?.player_name_key || user?.display_name);
    if (nameKey) admins[teamId] = { uid: String(team.admin_uid), nameKey };
  }

  await db.runTransaction(async (tx) => {
    const match = (await tx.get(matchRef)).data();
    // The flag makes a retried or duplicated trigger a no-op.
    if (!match || match.stats_applied === true || !isFinishedMatch(match.status)) return;

    const result = summarizeResult(match);
    const players = buildCareerContributions(match).map((contribution) => {
      const nameKey = normalizePlayerName(contribution.display_name);
      let uid = contribution.player_uid;
      if (!uid) {
        const teamId = contribution.team_ids.find((id) => admins[id]?.nameKey === nameKey);
        if (teamId) uid = admins[teamId].uid;
      }
      const teamId = contribution.team_ids[0] || '';
      const statsId = uid
        ? `user_${uid}`
        : `name_${crypto.createHash('sha1').update(`${teamId}|${nameKey}`).digest('hex')}`;
      return { contribution, nameKey, uid, teamId, statsRef: db.collection('player_stats').doc(statsId) };
    });

    const uids = [...new Set(players.map((player) => player.uid).filter(Boolean))];
    const userRefs = uids.map((uid) => db.collection('users').doc(uid));
    const statsRefs = [...new Map(players.map((player) => [player.statsRef.path, player.statsRef])).values()];
    const refs = [...userRefs, ...statsRefs];
    const snaps = refs.length > 0 ? await tx.getAll(...refs) : [];
    const current = new Map(snaps.map((snap) => [snap.ref.path, snap.exists ? snap.data() : null]));
    const existingUsers = new Set(
      userRefs.filter((ref) => current.get(ref.path)).map((ref) => ref.path),
    );

    // Running totals, so a person who appears twice (uid row + name row) is
    // merged once per row but counted as one match.
    const careers = new Map();
    const statsDocs = new Map();
    for (const player of players) {
      const entry = recentMatchEntry(match, player.contribution, result, matchId);
      if (player.uid) {
        const path = db.collection('users').doc(player.uid).path;
        if (existingUsers.has(path)) {
          const seen = careers.has(path);
          const base = seen ? careers.get(path) : (current.get(path).career_stats || {});
          const added = seen ? { ...player.contribution, matches_played: 0 } : player.contribution;
          const merged = careerStatsAfterMatch(base, added, entry);
          if (seen) {
            const previous = base.recent_matches?.[0] || {};
            merged.recent_matches[0] = {
              ...entry,
              runs: entry.runs + Number(previous.runs || 0),
              wickets: entry.wickets + Number(previous.wickets || 0),
            };
          }
          careers.set(path, merged);
        }
      }
      const statsPath = player.statsRef.path;
      const seen = statsDocs.has(statsPath);
      const base = seen ? statsDocs.get(statsPath) : (current.get(statsPath) || {});
      const added = seen ? { ...player.contribution, matches_played: 0 } : player.contribution;
      statsDocs.set(statsPath, {
        ...mergeCareerStats(base, added),
        display_name: player.contribution.display_name,
        name_key: player.nameKey,
        team_id: player.teamId,
        linked_uid: player.uid || null,
      });
    }

    for (const ref of userRefs) {
      if (careers.has(ref.path)) {
        tx.update(ref, { career_stats: careers.get(ref.path), updated_at: FieldValue.serverTimestamp() });
      }
    }
    for (const ref of statsRefs) {
      tx.set(ref, { ...statsDocs.get(ref.path), updated_at: FieldValue.serverTimestamp() });
    }
    tx.update(matchRef, {
      stats_applied: true,
      stats_applied_at: FieldValue.serverTimestamp(),
    });
  });
}

/**
 * A tournament match finished: close its fixture, move the winner on in a
 * knockout, and rebuild the points table and leaderboards from every match
 * of the tournament (so it is always the whole truth, never an increment).
 */
async function applyTournamentResult(matchId) {
  const matchRef = db.collection('matches').doc(matchId);
  await db.runTransaction(async (tx) => {
    const match = (await tx.get(matchRef)).data();
    if (!match || !match.tournament_id || !match.fixture_id || !isFinishedMatch(match.status)) return;

    const tournamentRef = db.collection('tournaments').doc(String(match.tournament_id));
    const [tournamentSnap, fixturesSnap, matchesSnap] = await Promise.all([
      tx.get(tournamentRef),
      tx.get(tournamentRef.collection('fixtures')),
      tx.get(db.collection('matches').where('tournament_id', '==', match.tournament_id)),
    ]);
    if (!tournamentSnap.exists) return;
    const tournament = tournamentSnap.data();
    const fixtures = new Map(fixturesSnap.docs.map((doc) => [doc.id, { ...doc.data(), id: doc.id }]));
    const fixture = fixtures.get(String(match.fixture_id));
    if (!fixture) return;

    const result = summarizeResult(match);
    const knockout = tournament.format === 'knockout';
    if (!['completed', 'needs_tiebreak'].includes(fixture.status)) {
      // A knockout cannot move on without a winner.
      const needsTiebreak = knockout && result.type !== 'win';
      const closed = {
        status: needsTiebreak ? 'needs_tiebreak' : 'completed',
        winner_team_id: result.winnerTeamId,
        winner_team_name: result.winnerTeamName,
        result_text: result.text,
      };
      tx.update(tournamentRef.collection('fixtures').doc(fixture.id), {
        ...closed,
        updated_at: FieldValue.serverTimestamp(),
      });
      fixtures.set(fixture.id, { ...fixture, ...closed });
      if (knockout && result.type === 'win') {
        advanceKnockoutWinner(
          tx, tournamentRef, tournament, fixtures, fixture,
          { id: result.winnerTeamId, name: result.winnerTeamName },
          String(match.scorer_name || ''),
        );
      }
    }

    const matches = matchesSnap.docs.map((doc) => (doc.id === matchId ? match : doc.data()));
    tx.update(tournamentRef, {
      points_table: calculateStandings(tournament.teams, matches, tournament.points_config),
      leaderboards: buildTournamentLeaders(matches),
      status: tournamentStatusFor(fixtures),
      updated_at: FieldValue.serverTimestamp(),
    });
  });
}

// ===========================================================================
// TRIGGER: onMatchUpdated
// ===========================================================================
exports.onMatchUpdated = onDocumentUpdated(
  { document: 'matches/{matchId}', region: 'asia-south1' },
  async (event) => {
    const before = event.data?.before.data();
    const after = event.data?.after.data();
    if (!before || !after) return;
    const matchId = event.params.matchId;

    if (after.status === 'live' && before.status !== 'live') {
      try {
        await markFixtureLive(after);
      } catch (error) {
        logger.error('markFixtureLive failed', { matchId, error: String(error) });
      }
    }

    if (isFinishedMatch(after.status) && !isFinishedMatch(before.status)) {
      // Independent steps: a problem with one must not block the other.
      try {
        await applyCareerStats(matchId);
      } catch (error) {
        logger.error('applyCareerStats failed', { matchId, error: String(error) });
      }
      try {
        await applyTournamentResult(matchId);
      } catch (error) {
        logger.error('applyTournamentResult failed', { matchId, error: String(error) });
      }
    }
  },
);
