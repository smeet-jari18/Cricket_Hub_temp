import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../l10n/generated/app_localizations.dart';
import '../models/booking_model.dart';

/// Wording for bookings, in the reader's language. Firestore stores codes
/// (`pending_payment`, `2026-12-14`); nothing on screen should show them raw.

/// '₹1500' from paise.
String rupees(int paise) => '₹${(paise / 100).round()}';

String bookingStatusText(AppLocalizations l10n, String status) {
  switch (status) {
    case 'held':
      return l10n.bkStatusHeld;
    case 'pending_payment':
      return l10n.bkStatusPendingPayment;
    case 'confirmed':
      return l10n.confirmed;
    case 'cancelled':
      return l10n.bkStatusCancelled;
    case 'completed':
      return l10n.matchStatusCompleted;
    case 'no_show':
      return l10n.bkStatusNoShow;
    case 'declined':
      return l10n.bkStatusDeclined;
    default:
      return status.replaceAll('_', ' ');
  }
}

/// Where the money stands for [booking].
String paymentStatusText(AppLocalizations l10n, Booking booking) {
  if (booking.paymentStatus == 'refunded' ||
      booking.paymentStatus == 'partially_refunded') {
    return l10n.bkPayRefunded;
  }
  if (booking.paymentMethod == 'cod') {
    if (booking.isConfirmed || booking.isCompleted) {
      return l10n.bkPayCashReceived;
    }
    return booking.isCancelled ? l10n.bkPayNotNeeded : l10n.bkPayCashDue;
  }
  switch (booking.paymentStatus) {
    case 'authorized':
    case 'captured':
      return l10n.bkPayPaid;
    case 'failed':
      return l10n.bkPayFailed;
    default:
      return booking.isCancelled ? l10n.bkPayNotNeeded : l10n.bkPayNotPaid;
  }
}

String refundStatusText(AppLocalizations l10n, String status) {
  switch (status) {
    case 'requested':
      return l10n.bkRefundRequested;
    case 'processed':
      return l10n.bkPayRefunded;
    case 'failed':
      return l10n.bkRefundFailed;
    default:
      return l10n.bkRefundNone;
  }
}

String paymentMethodText(AppLocalizations l10n, Booking booking) {
  if (booking.paymentMethod != 'cod') return l10n.bkMethodOnline;
  return booking.isUmpireBooking ? l10n.bkMethodCashUmpire : l10n.bkPayCash;
}

/// '2 hours', '1 hour', '1 h 30 min'.
String durationText(AppLocalizations l10n, int minutes) {
  if (minutes <= 0) return '—';
  if (minutes % 60 == 0) return l10n.bkHours(minutes ~/ 60);
  if (minutes < 60) return l10n.minutesShort(minutes);
  return l10n.bkHoursMinutes(minutes ~/ 60, minutes % 60);
}

/// 'Mon, 14 Dec 2026' for a `YYYY-MM-DD` booking date, in the app language.
String bookingDateText(BuildContext context, String isoDate) {
  final date = DateTime.tryParse(isoDate);
  if (date == null) return isoDate;
  return formatLocalized(context, 'EEE, d MMM yyyy', date);
}

/// [DateFormat] in the app language; falls back to English when the locale's
/// date symbols are not loaded.
String formatLocalized(BuildContext context, String pattern, DateTime date) {
  final tag = Localizations.maybeLocaleOf(context)?.toLanguageTag();
  try {
    return DateFormat(pattern, tag).format(date);
  } catch (_) {
    return DateFormat(pattern, 'en').format(date);
  }
}

/// Why a booking call failed, in words the player can act on. The server's
/// own messages are English-only, so the error code picks the sentence.
String bookingErrorText(AppLocalizations l10n, Object error) {
  if (error is FirebaseFunctionsException) {
    switch (error.code) {
      case 'aborted':
      case 'already-exists':
        return l10n.bkErrSlotTaken;
      case 'failed-precondition':
      case 'invalid-argument':
      case 'out-of-range':
        return l10n.bkErrSlotChanged;
      case 'not-found':
        return l10n.bkErrNotFound;
      case 'unauthenticated':
        return l10n.commonPleaseSignIn;
    }
  }
  return l10n.bkErrGeneric;
}
