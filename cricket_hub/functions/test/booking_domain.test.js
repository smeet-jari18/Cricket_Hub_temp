'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');
const rules = require('../booking_domain');

const ground = {
  open_time: '06:00',
  close_time: '22:00',
  slot_duration_minutes: 60,
  price_weekday_hourly: 1000,
  price_weekend_hourly: 1500,
};

function rejects(fn, code) {
  assert.throws(fn, (error) => error instanceof rules.BookingRuleError && error.code === code);
}

test('a multi-slot booking expands to every slot it covers', () => {
  assert.deepEqual(rules.expandGroundSlotKeys(ground, '06:00', '09:00'), [
    '06:00-07:00',
    '07:00-08:00',
    '08:00-09:00',
  ]);
  assert.deepEqual(rules.expandGroundSlotKeys(ground, '21:00', '22:00'), ['21:00-22:00']);
});

test('a range that does not line up with the ground slots is rejected', () => {
  rejects(() => rules.expandGroundSlotKeys(ground, '06:30', '07:30'), 'invalid-argument');
  rejects(() => rules.expandGroundSlotKeys(ground, '09:00', '06:00'), 'invalid-argument');
  rejects(() => rules.expandGroundSlotKeys(ground, '05:00', '07:00'), 'invalid-argument');
  rejects(() => rules.expandGroundSlotKeys(ground, '21:00', '23:00'), 'invalid-argument');
  rejects(() => rules.expandGroundSlotKeys(ground, '6am', '7am'), 'invalid-argument');
  rejects(
    () => rules.expandGroundSlotKeys({ ...ground, slot_duration_minutes: 120 }, '06:00', '07:00'),
    'invalid-argument',
  );
});

test('price comes from the ground rates, weekday vs weekend', () => {
  // 2026-12-14 is a Monday, 2026-12-13 a Sunday.
  assert.equal(rules.groundPricePaise(ground, '2026-12-14', 180), 300000);
  assert.equal(rules.groundPricePaise(ground, '2026-12-13', 60), 150000);
  rejects(() => rules.groundPricePaise({ ...ground, price_weekday_hourly: 0 }, '2026-12-14', 60),
    'failed-precondition');
  assert.equal(rules.platformFeePaise(300000), 15000);
});

test('a tampered price is refused, a matching or missing quote is fine', () => {
  rejects(() => rules.assertQuotedPrice(100, 300000), 'failed-precondition');
  assert.doesNotThrow(() => rules.assertQuotedPrice(300000, 300000));
  assert.doesNotThrow(() => rules.assertQuotedPrice(undefined, 300000));
});

test('past slots, bad dates and far-future dates cannot be booked', () => {
  const now = new Date('2026-12-11T10:00:00+05:30');
  rejects(() => rules.assertBookableTime('2026-12-11', '09:00', now), 'failed-precondition');
  rejects(() => rules.assertBookableTime('2026-12-11', '10:00', now), 'failed-precondition');
  rejects(() => rules.assertBookableTime('2025-01-01', '09:00', now), 'failed-precondition');
  rejects(() => rules.assertBookableTime('2027-12-11', '09:00', now), 'failed-precondition');
  rejects(() => rules.assertBookableTime('2026-02-30', '09:00', now), 'invalid-argument');
  rejects(() => rules.assertBookableTime('tomorrow', '09:00', now), 'invalid-argument');
  assert.doesNotThrow(() => rules.assertBookableTime('2026-12-11', '11:00', now));
});

test('the past check uses IST, not the server clock zone', () => {
  // 20:00 UTC on the 10th is already 01:30 IST on the 11th.
  const now = new Date('2026-12-10T20:00:00Z');
  rejects(() => rules.assertBookableTime('2026-12-11', '01:00', now), 'failed-precondition');
  assert.doesNotThrow(() => rules.assertBookableTime('2026-12-11', '02:00', now));
});

test('slotBlockReason: booked, blocked and live holds block; stale or own holds do not', () => {
  const now = new Date('2026-12-11T10:00:00Z');
  const later = new Date('2026-12-11T10:05:00Z');
  const earlier = new Date('2026-12-11T09:55:00Z');
  assert.equal(rules.slotBlockReason(undefined, 'me', now), null);
  assert.equal(rules.slotBlockReason({ status: 'available' }, 'me', now), null);
  assert.match(rules.slotBlockReason({ status: 'booked' }, 'me', now), /already booked/);
  assert.match(rules.slotBlockReason({ status: 'blocked' }, 'me', now), /closed/);
  assert.match(
    rules.slotBlockReason({ status: 'held', held_by: 'other', held_until: later }, 'me', now),
    /Someone else/,
  );
  assert.equal(
    rules.slotBlockReason({ status: 'held', held_by: 'other', held_until: earlier }, 'me', now),
    null,
  );
  assert.equal(
    rules.slotBlockReason({ status: 'held', held_by: 'me', held_until: later }, 'me', now),
    null,
  );
  // Firestore Timestamps expose toDate().
  assert.match(
    rules.slotBlockReason(
      { status: 'held', held_by: 'other', held_until: { toDate: () => later } }, 'me', now),
    /Someone else/,
  );
});

test('umpire windows: only the known ones, priced from the umpire rates', () => {
  const full = rules.umpireWindowFor('08:00', '20:00');
  const morning = rules.umpireWindowFor('06:00', '09:00');
  rejects(() => rules.umpireWindowFor('06:00', '10:00'), 'invalid-argument');
  assert.equal(rules.umpirePricePaise({ day_rate: 1500, hourly_rate: 300 }, full), 150000);
  assert.equal(rules.umpirePricePaise({ day_rate: 1500, hourly_rate: 300 }, morning), 90000);
  assert.equal(rules.umpirePricePaise({ day_rate: 0, hourly_rate: 300 }, full), 360000);
  rejects(() => rules.umpirePricePaise({ day_rate: 1500, hourly_rate: 0 }, morning),
    'failed-precondition');
});

test('overlapping umpire windows are detected', () => {
  assert.equal(rules.rangesOverlap('08:00-20:00', '12:00-15:00'), true);
  assert.equal(rules.rangesOverlap('06:00-09:00', '08:00-20:00'), true);
  assert.equal(rules.rangesOverlap('06:00-09:00', '12:00-15:00'), false);
  assert.equal(rules.rangesOverlap('06:00-09:00', '09:00-12:00'), false);
  assert.equal(rules.rangesOverlap('garbage', '09:00-12:00'), false);
});

test('slot keys of a booking: new multi-key bookings and legacy single key', () => {
  assert.deepEqual(
    rules.slotKeysForBooking({ slot_keys: ['06:00-07:00', '07:00-08:00'], slot_start: '06:00', slot_end: '08:00' }),
    ['06:00-07:00', '07:00-08:00'],
  );
  assert.deepEqual(rules.slotKeysForBooking({ slot_start: '06:00', slot_end: '08:00' }), ['06:00-08:00']);
});

test('only slots still assigned to the booking are released', () => {
  const booking = { slot_keys: ['06:00-07:00', '07:00-08:00'] };
  const slotMap = {
    '06:00-07:00': { status: 'booked', booking_id: 'b1' },
    '07:00-08:00': { status: 'booked', booking_id: 'someone-else' },
  };
  assert.deepEqual(rules.keysOwnedByBooking(slotMap, booking, 'b1'), ['06:00-07:00']);
  assert.deepEqual(rules.keysOwnedByBooking(undefined, booking, 'b1'), []);
});

test('refund is owed only for money collected online', () => {
  const now = new Date('2026-12-11T10:00:00+05:30');
  const paid = {
    payment_method: 'razorpay',
    payment_status: 'captured',
    razorpay_payment_id: 'pay_1',
    amount_paise: 300000,
    date: '2026-12-13',
    slot_start: '10:00',
  };
  assert.equal(rules.refundAmountPaise(paid, now), 300000);
  assert.equal(rules.refundAmountPaise({ ...paid, date: '2026-12-12', slot_start: '06:00' }, now), 150000);
  assert.equal(rules.refundAmountPaise({ ...paid, date: '2026-12-11', slot_start: '18:00' }, now), 0);
  // Cash on ground / unpaid hold: nothing was paid, nothing to refund.
  assert.equal(
    rules.refundAmountPaise({ ...paid, payment_method: 'cod', payment_status: 'pending', razorpay_payment_id: undefined }, now),
    0,
  );
  assert.equal(
    rules.refundAmountPaise({ ...paid, payment_status: 'pending', razorpay_payment_id: undefined }, now),
    0,
  );
});
