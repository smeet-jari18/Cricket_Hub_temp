# Payments & Cloud Functions setup

What has to be done in the Razorpay and Firebase consoles before online
payment works in the real project. Nothing here is needed for local testing:
the emulator suite runs everything except the Razorpay checkout itself, and
"Pay at ground" (cash) bookings work without Razorpay.

All commands run inside `cricket_hub/`. The project id is `crickethub-dev`
and every function runs in the `asia-south1` region.

## 1. Blaze plan

Cloud Functions and Secret Manager need the pay-as-you-go plan. Without it,
`firebase deploy --only functions` stops with "billing account required".

1. Open <https://console.firebase.google.com/project/crickethub-dev/usage>.
2. **Modify plan** → **Blaze**, and attach a billing account.
3. Set a budget alert so a surprise bill is not possible.

The plan includes a free monthly allowance. Check the current limits on the
Firebase pricing page before going live.

## 2. Razorpay test keys

1. Create an account at <https://dashboard.razorpay.com/> and switch to
   **Test Mode**.
2. **Settings → API Keys → Generate Test Key**. Save both values; the secret
   is shown only once.
   - Key ID (starts with `rzp_test_`)
   - Key Secret
3. **Settings → Webhooks → Create New Webhook**. Leave the URL empty for now,
   select the events `payment.captured`, `payment.failed` and
   `refund.processed`, and save the **Webhook Secret**.

## 3. QR token secret

Booking QR codes are signed, so the ground owner's scanner can trust them.
Any long random string works:

```bash
node -e "console.log(require('crypto').randomBytes(32).toString('hex'))"
```

## 4. Store the four secrets

```bash
firebase functions:secrets:set RAZORPAY_KEY_ID
firebase functions:secrets:set RAZORPAY_KEY_SECRET
firebase functions:secrets:set RAZORPAY_WEBHOOK_SECRET
firebase functions:secrets:set QR_JWT_SECRET
```

For the **local emulator**, put the same four names in
`functions/.secret.local` instead (one `NAME=value` per line). That file is
gitignored; placeholder values are enough because the emulator never talks to
Razorpay. `functions/.env.example` shows the format.

## 5. Deploy

```bash
firebase deploy --only firestore:rules,firestore:indexes,storage
firebase deploy --only functions
```

Functions that should be listed after the deploy:

| Kind | Functions |
|---|---|
| Callable | `createBookingHold`, `createRazorpayOrder`, `verifyRazorpayPayment`, `onBookingCancelled`, `validateBookingQR`, `generateTournamentFixtures`, `resolveKnockoutTie` |
| HTTP | `razorpayWebhook` |
| Scheduled | `expireStaleHolds` (every 5 minutes), `weeklyPayoutDigest` (Mondays 09:00 IST) |
| Firestore triggers | `onBookingCreated`, `onBookingCompleted`, `releaseSlotsOnCancel`, `aggregateGroundRating`, `onMatchUpdated` |

## 6. Point the Razorpay webhook at the function

Razorpay dashboard → **Webhooks** → edit the webhook from step 2 and set the
URL to:

```
https://asia-south1-crickethub-dev.cloudfunctions.net/razorpayWebhook
```

## 7. Try one booking end to end

1. A ground must be **active and verified** to appear in the list. Create one
   from the app (Menu → Ground owner panel) and approve it from the admin
   verification queue — see [ADMIN_SETUP.md](ADMIN_SETUP.md).
2. Open the ground, pick a slot, choose **Online**, and pay with a Razorpay
   test card.
3. The success screen shows a QR code. In Firestore, `bookings/{id}` should be
   `confirmed`, and the slot in `grounds/{id}/slots/{date}` should be
   `booked`.

## How money is calculated

These rules live in `functions/booking_domain.js` and are unit-tested. The
server decides the price; the app only displays it.

| Rule | Value |
|---|---|
| Platform fee | 5% of the booking amount |
| Slot hold while paying | 10 minutes, then the slot is released |
| Booking window | up to 60 days ahead |
| Refund, cancelled 24 h or more before the slot | 100% |
| Refund, cancelled 12–24 h before | 50% |
| Refund, cancelled later than that | none |
| Cash bookings and unpaid holds | nothing to refund |

## Troubleshooting

| Symptom | Check |
|---|---|
| "Billing account required" on deploy | Step 1 (Blaze plan). |
| "Permission denied" on a Firestore read | Rules were not deployed: `firebase deploy --only firestore:rules`. |
| Razorpay checkout does not open | `firebase functions:secrets:access RAZORPAY_KEY_ID` should print the `rzp_test_…` key. Redeploy the functions after changing a secret. |
| Webhook signature fails | The secret in the Razorpay dashboard and `RAZORPAY_WEBHOOK_SECRET` must be the same string. |
| Paid, the app was closed during checkout, and the booking never became `confirmed` | The app normally confirms the payment itself (`verifyRazorpayPayment`). The webhook is the backup for exactly this case, so check its URL (step 6). |
