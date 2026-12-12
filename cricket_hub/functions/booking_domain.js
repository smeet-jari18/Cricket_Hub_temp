'use strict';

/**
 * Pure booking rules (no Firebase imports) so they can be unit-tested.
 *
 * The server - not the app - decides which slots a booking covers, what it
 * costs, and whether it is still in the future. Everything here works in IST
 * (Asia/Kolkata), the timezone the grounds operate in.
 */

const PLATFORM_FEE_PCT = 0.05;
const MAX_ADVANCE_DAYS = 60;
const IST_OFFSET = '+05:30';

/** The windows an umpire can be booked for (mirrors UmpireBookingWindow). */
const UMPIRE_WINDOWS = [
  { id: 'morning', start: '06:00', end: '09:00', minutes: 180, fullDay: false },
  { id: 'afternoon', start: '12:00', end: '15:00', minutes: 180, fullDay: false },
  { id: 'evening', start: '17:00', end: '20:00', minutes: 180, fullDay: false },
  { id: 'full_day', start: '08:00', end: '20:00', minutes: 720, fullDay: true },
];

class BookingRuleError extends Error {
  /** @param {string} code an HttpsError code  @param {string} message */
  constructor(code, message) {
    super(message);
    this.name = 'BookingRuleError';
    this.code = code;
  }
}

function fail(code, message) {
  throw new BookingRuleError(code, message);
}

function timeToMinutes(value) {
  const match = /^([01]\d|2[0-3]):([0-5]\d)$/.exec(String(value || ''));
  if (!match) fail('invalid-argument', `Invalid time: ${value}`);
  return Number(match[1]) * 60 + Number(match[2]);
}

function minutesToTime(mins) {
  return `${String(Math.floor(mins / 60)).padStart(2, '0')}:${String(mins % 60).padStart(2, '0')}`;
}

function isValidIsoDate(date) {
  if (!/^\d{4}-\d{2}-\d{2}$/.test(String(date || ''))) return false;
  const parsed = new Date(`${date}T00:00:00Z`);
  return !Number.isNaN(parsed.getTime()) && parsed.toISOString().slice(0, 10) === date;
}

/** The instant a slot starts, reading `date` + `time` as IST wall-clock. */
function slotStartInstant(date, time) {
  return new Date(`${date}T${time}:00${IST_OFFSET}`);
}

/**
 * Rejects malformed dates, slots that have already started, and dates
 * unreasonably far ahead.
 */
function assertBookableTime(date, slotStart, now = new Date()) {
  if (!isValidIsoDate(date)) fail('invalid-argument', 'date must be YYYY-MM-DD.');
  timeToMinutes(slotStart);
  const start = slotStartInstant(date, slotStart);
  if (start.getTime() <= now.getTime()) {
    fail('failed-precondition', 'This time has already passed. Pick a later slot.');
  }
  if (start.getTime() - now.getTime() > MAX_ADVANCE_DAYS * 86_400_000) {
    fail('failed-precondition', `Bookings open ${MAX_ADVANCE_DAYS} days ahead.`);
  }
}

/** Every slot key a ground offers in a day, in order. */
function groundSlotKeys(ground) {
  const open = timeToMinutes(ground.open_time || '06:00');
  const close = timeToMinutes(ground.close_time || '22:00');
  const step = Number(ground.slot_duration_minutes || 120);
  const keys = [];
  if (!(step > 0)) return keys;
  for (let t = open; t + step <= close; t += step) {
    keys.push(`${minutesToTime(t)}-${minutesToTime(t + step)}`);
  }
  return keys;
}

/**
 * The individual slot keys covered by a booking from `slotStart` to
 * `slotEnd`. The range must line up exactly with the ground's own slots -
 * a 06:00-09:00 booking on a 1-hour ground is the three keys
 * 06:00-07:00, 07:00-08:00, 08:00-09:00, each of which is locked.
 */
function expandGroundSlotKeys(ground, slotStart, slotEnd) {
  const start = timeToMinutes(slotStart);
  const end = timeToMinutes(slotEnd);
  if (end <= start) fail('invalid-argument', 'slotEnd must be after slotStart.');
  const covered = groundSlotKeys(ground).filter((key) => {
    const [a, b] = key.split('-').map(timeToMinutes);
    return a >= start && b <= end;
  });
  const step = Number(ground.slot_duration_minutes || 120);
  const lines = covered.length > 0 &&
    covered[0].split('-')[0] === minutesToTime(start) &&
    covered[covered.length - 1].split('-')[1] === minutesToTime(end) &&
    covered.length * step === end - start;
  if (!lines) {
    fail('invalid-argument', 'That time does not match this ground\'s slots.');
  }
  return covered;
}

function isWeekend(date) {
  const day = new Date(`${date}T00:00:00Z`).getUTCDay();
  return day === 0 || day === 6;
}

/** Price of `minutes` on `date`, in paise, from the ground's own rates. */
function groundPricePaise(ground, date, minutes) {
  const rate = Number(
    isWeekend(date) ? ground.price_weekend_hourly : ground.price_weekday_hourly,
  ) || 0;
  const amount = Math.round((rate * minutes * 100) / 60);
  if (amount <= 0) fail('failed-precondition', 'This ground has no price set.');
  return amount;
}

function umpireWindowFor(slotStart, slotEnd) {
  const window = UMPIRE_WINDOWS.find((w) => w.start === slotStart && w.end === slotEnd);
  if (!window) fail('invalid-argument', 'Unknown umpire booking window.');
  return window;
}

/** Full day uses the day rate when set; otherwise hours x hourly rate. */
function umpirePricePaise(umpire, window) {
  const dayRate = Number(umpire.day_rate) || 0;
  const hourlyRate = Number(umpire.hourly_rate) || 0;
  const amount = window.fullDay && dayRate > 0
    ? dayRate * 100
    : hourlyRate * (window.minutes / 60) * 100;
  if (amount <= 0) fail('failed-precondition', 'This umpire has no rate set for this window.');
  return Math.round(amount);
}

function platformFeePaise(amountPaise) {
  return Math.round(amountPaise * PLATFORM_FEE_PCT);
}

/**
 * The app shows a price before it books. If that is no longer the real
 * price, stop instead of charging something the customer never saw.
 */
function assertQuotedPrice(clientAmountPaise, serverAmountPaise) {
  const quoted = Number(clientAmountPaise);
  if (Number.isFinite(quoted) && quoted > 0 && quoted !== serverAmountPaise) {
    fail('failed-precondition', 'The price for this booking has changed. Please review it and try again.');
  }
}

function rangesOverlap(keyA, keyB) {
  try {
    const [a1, a2] = String(keyA).split('-').map(timeToMinutes);
    const [b1, b2] = String(keyB).split('-').map(timeToMinutes);
    return a1 < b2 && b1 < a2;
  } catch (_) {
    return false;
  }
}

function toDate(value) {
  if (!value) return null;
  if (value instanceof Date) return value;
  if (typeof value.toDate === 'function') return value.toDate();
  return null;
}

/**
 * Why a slot entry cannot be taken by `organizerUid`, or null when it is
 * free. An expired hold, or the caller's own hold, does not block.
 */
function slotBlockReason(entry, organizerUid, now = new Date()) {
  const status = entry?.status || 'available';
  if (status === 'booked') return 'This slot is already booked.';
  if (status === 'blocked') return 'This slot is closed.';
  if (status === 'held' && entry.held_by !== organizerUid) {
    const heldUntil = toDate(entry.held_until) || new Date(0);
    if (heldUntil > now) {
      return 'Someone else is booking this slot. Try again in 10 minutes.';
    }
  }
  return null;
}

/** Slot-map keys a booking occupies (older bookings stored a single key). */
function slotKeysForBooking(booking) {
  if (Array.isArray(booking.slot_keys) && booking.slot_keys.length > 0) {
    return booking.slot_keys.map(String);
  }
  return [`${booking.slot_start}-${booking.slot_end}`];
}

/**
 * Of a booking's keys, the ones the slot map still assigns to it. Guards
 * against freeing a slot that has since been given to someone else.
 */
function keysOwnedByBooking(slotMap, booking, bookingId) {
  return slotKeysForBooking(booking).filter((key) => {
    const entry = (slotMap || {})[key];
    return entry && entry.booking_id === bookingId;
  });
}

/** Money actually received online for this booking. */
function isPaidOnline(booking) {
  return booking.payment_method === 'razorpay' &&
    ['authorized', 'captured'].includes(booking.payment_status) &&
    Boolean(booking.razorpay_payment_id);
}

/**
 * Refund owed on cancellation: >=24h before the slot 100%, 12-24h 50%,
 * later 0% - and nothing at all when no money was collected (cash bookings,
 * unpaid holds).
 */
function refundAmountPaise(booking, now = new Date()) {
  if (!isPaidOnline(booking)) return 0;
  const start = slotStartInstant(booking.date, booking.slot_start);
  if (Number.isNaN(start.getTime())) return 0;
  const hoursUntil = (start.getTime() - now.getTime()) / 3_600_000;
  if (hoursUntil >= 24) return Number(booking.amount_paise) || 0;
  if (hoursUntil >= 12) return Math.round((Number(booking.amount_paise) || 0) / 2);
  return 0;
}

module.exports = {
  BookingRuleError,
  MAX_ADVANCE_DAYS,
  PLATFORM_FEE_PCT,
  UMPIRE_WINDOWS,
  assertBookableTime,
  assertQuotedPrice,
  expandGroundSlotKeys,
  groundPricePaise,
  groundSlotKeys,
  isPaidOnline,
  isValidIsoDate,
  keysOwnedByBooking,
  platformFeePaise,
  rangesOverlap,
  refundAmountPaise,
  slotBlockReason,
  slotKeysForBooking,
  slotStartInstant,
  umpirePricePaise,
  umpireWindowFor,
};
