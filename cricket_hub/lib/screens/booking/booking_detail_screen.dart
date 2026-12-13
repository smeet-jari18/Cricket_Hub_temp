import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../core/app_theme.dart';
import '../../core/booking_text.dart';
import '../../models/booking_model.dart';
import '../../providers/auth_provider.dart';
import '../../services/booking_service.dart';
import 'leave_review_screen.dart';
import '../../l10n/generated/app_localizations.dart';

/// Sprint 11's `booking_detail_screen.dart`.
///
/// Single place to see a booking: status timeline, money breakdown, the QR
/// (for the venue) and the cancel action. `cancelBooking` and `getBooking`
/// existed in `BookingService` but had no caller before this screen.
class BookingDetailScreen extends StatelessWidget {
  const BookingDetailScreen({super.key});

  static const String route = '/booking-detail';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final arg = ModalRoute.of(context)?.settings.arguments;
    if (arg is! Booking) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.booking)),
        body: Center(child: Text(l10n.no_booking_selected)),
      );
    }

    // Live-update the booking so a status flip (webhook confirming the
    // payment) is reflected without leaving the screen.
    return StreamBuilder<Booking?>(
      stream: context.read<BookingService>().bookingStream(arg.id),
      initialData: arg,
      builder: (context, snapshot) {
        final booking = snapshot.data ?? arg;
        return _Body(booking: booking);
      },
    );
  }
}

class _Body extends StatefulWidget {
  const _Body({required this.booking});

  final Booking booking;

  @override
  State<_Body> createState() => _BodyState();
}

class _BodyState extends State<_Body> {
  bool _busy = false;

  Booking get _b => widget.booking;

  String? get _uid => context.read<AuthProvider>().firebaseUser?.uid;

  /// Only the organizer may cancel (the server refuses anyone else), and
  /// only a booking that is still open.
  bool get _canCancel =>
      _uid != null &&
      _uid == _b.organizerUid &&
      !_b.isCancelled &&
      !_b.isCompleted &&
      _b.status != 'no_show';

  /// Ground owner, booking already confirmed, match is over.
  bool get _canMarkCompleted =>
      _uid != null &&
      _uid == _b.counterpartyUid &&
      _b.isGroundBooking &&
      _b.isConfirmed;

  /// The ground owner holding this booking, looking at an unpaid COD booking.
  /// Only they may confirm the cash, and only while it is `pending_payment`.
  bool get _canConfirmCash =>
      _uid != null &&
      _uid == _b.counterpartyUid &&
      _b.isGroundBooking &&
      _b.isPendingPayment &&
      _b.paymentMethod == 'cod';

  // ---------------------------------------------------------------------------
  // Actions
  // ---------------------------------------------------------------------------

  Future<void> _confirmCash() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      await context.read<BookingService>().confirmCodBooking(_b.id);
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.cash_received_booking_confirmed)),
      );
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.errCouldNotConfirm('$e'))),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _markCompleted() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      await context.read<BookingService>().markBookingCompleted(_b.id);
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.match_closed_the_player_can_rate)),
      );
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.errCouldNotCloseBooking('$e'))),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _cancel() async {
    final l10n = AppLocalizations.of(context);
    final refundPaise = _b.computeRefundAmountPaise();
    final refund = rupees(refundPaise);
    // Promise a refund only for money that was really paid online; an unpaid
    // cash booking has nothing to give back.
    final String message;
    if (!_b.isPaidOnline) {
      message = l10n.bkCancelNothingPaid;
    } else if (refundPaise >= _b.amountPaise) {
      message = l10n.bkCancelRefundFull(refund);
    } else if (refundPaise > 0) {
      message = l10n.bkCancelRefundPartial(refund);
    } else {
      message = l10n.bkCancelRefundNone;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.cancel_this_booking),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.keep_it),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.cancel_booking,
                style: const TextStyle(color: AppTheme.danger)),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _busy = true);
    try {
      await context
          .read<BookingService>()
          .cancelBooking(bookingId: _b.id, reason: 'Cancelled by organizer');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.booking_cancelled)),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(bookingErrorText(l10n, e))),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Reviews are tied to this booking — `firestore.rules` only accepts a
  /// review whose `booking_id` is `completed` and belongs to the reviewer.
  /// Umpire bookings review the umpire, ground bookings review the ground.
  void _openReview() {
    Navigator.pushNamed(
      context,
      LeaveReviewScreen.route,
      arguments: LeaveReviewArgs(
        bookingId: _b.id,
        groundId: _b.isUmpireBooking ? '' : _b.resourceId,
        groundName: _b.resourceName,
        umpireUid: _b.isUmpireBooking ? _b.counterpartyUid : null,
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final uid = context.watch<AuthProvider>().appUser?.uid;
    final isOrganizer = uid != null && uid == _b.organizerUid;
    // "Total paid" would be a lie for a cash booking nobody has paid yet.
    final moneyCollected = _b.isPaidOnline ||
        (_b.paymentMethod == 'cod' && (_b.isConfirmed || _b.isCompleted));

    return Scaffold(
      appBar: AppBar(title: Text(l10n.booking_details)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _Header(booking: _b),
          const SizedBox(height: 16),
          _Section(
            title: l10n.when_where,
            rows: [
              (
                _b.isUmpireBooking ? l10n.umpire : l10n.bkGround,
                _b.resourceName.isEmpty ? '—' : _b.resourceName,
              ),
              (l10n.bkDate, bookingDateText(context, _b.date)),
              (l10n.bkTime, '${_b.slotStart} – ${_b.slotEnd}'),
              (l10n.bkDuration, durationText(l10n, _b.durationMinutes)),
            ],
          ),
          const SizedBox(height: 12),
          _Section(
            title: l10n.money,
            rows: [
              (moneyCollected ? l10n.bkTotalPaid : l10n.bkAmountDue,
                  _b.amountDisplay),
              // The split is the owner's / umpire's business, not the
              // player's: they pay the amount above and nothing more.
              if (!isOrganizer) ...[
                (l10n.bkPlatformFee, _b.platformFeeDisplay),
                (
                  _b.isUmpireBooking ? l10n.bkUmpirePayout : l10n.bkOwnerPayout,
                  rupees(_b.payoutAmountPaise),
                ),
              ],
              (l10n.bkMethod, paymentMethodText(l10n, _b)),
              (l10n.bkPayment, paymentStatusText(l10n, _b)),
            ],
          ),
          const SizedBox(height: 12),
          _Section(
            title: l10n.people,
            rows: [
              (l10n.bkOrganizer,
                  _b.organizerName.isEmpty ? '—' : _b.organizerName),
              (
                _b.isUmpireBooking ? l10n.umpire : l10n.ground_owner,
                _b.counterpartyName.isEmpty ? '—' : _b.counterpartyName,
              ),
            ],
          ),
          if (_b.notes != null && _b.notes!.isNotEmpty) ...[
            const SizedBox(height: 12),
            _Section(title: l10n.notes, rows: [(l10n.bkNote, _b.notes!)]),
          ],
          if (_b.refundAmountPaise > 0) ...[
            const SizedBox(height: 12),
            _Section(
              title: l10n.refund,
              rows: [
                (l10n.bkAmount, rupees(_b.refundAmountPaise)),
                (l10n.bkStatus, refundStatusText(l10n, _b.refundStatus)),
              ],
            ),
          ],
          if (_b.hasQrCode) ...[
            const SizedBox(height: 16),
            _QrCard(token: _b.qrToken!),
          ],
          const SizedBox(height: 24),
          if (isOrganizer && _b.isCompleted)
            OutlinedButton.icon(
              onPressed: _openReview,
              icon: const Icon(Icons.star_outline_rounded),
              label: Text(
                _b.isUmpireBooking ? l10n.bkRateUmpire : l10n.bkRateGround,
              ),
            ),
          if (_canConfirmCash) ...[
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: _busy ? null : _confirmCash,
              icon: const Icon(Icons.payments_rounded),
              label: Text(
                _busy ? l10n.bkConfirming : l10n.bkCashReceivedConfirm,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.ownerCashConfirmHelp,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary),
            ),
          ],
          if (_canMarkCompleted) ...[
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: _busy ? null : _markCompleted,
              icon: const Icon(Icons.sports_cricket_rounded),
              label: Text(_busy ? l10n.bkClosing : l10n.bkMatchPlayedClose),
            ),
          ],
          if (_canCancel) ...[
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _busy ? null : _cancel,
              icon: const Icon(Icons.close_rounded, color: AppTheme.danger),
              label: Text(
                _busy ? l10n.bkCancelling : l10n.cancel_booking,
                style: const TextStyle(color: AppTheme.danger),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Pieces
// -----------------------------------------------------------------------------

class _Header extends StatelessWidget {
  const _Header({required this.booking});

  final Booking booking;

  Color get _color {
    switch (booking.status) {
      case 'confirmed':
        return AppTheme.boundaryFour;
      case 'cancelled':
      case 'no_show':
        return AppTheme.danger;
      case 'completed':
        return AppTheme.primary;
      default:
        return AppTheme.accent;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _color.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            bookingStatusText(l10n, booking.status).toUpperCase(),
            style: TextStyle(
              fontSize: 11,
              letterSpacing: 1.2,
              fontWeight: FontWeight.w800,
              color: _color,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            booking.amountDisplay,
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 2),
          Text(
            booking.id,
            style: const TextStyle(
              fontSize: 11,
              color: AppTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.rows});

  final String title;
  final List<(String, String)> rows;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title.toUpperCase(),
              style: const TextStyle(
                fontSize: 10,
                letterSpacing: 1,
                fontWeight: FontWeight.w800,
                color: AppTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 10),
            for (final (label, value) in rows)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 120,
                      child: Text(
                        label,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        value,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _QrCard extends StatelessWidget {
  const _QrCard({required this.token});

  final String token;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            Text(
              l10n.show_this_at_the_ground,
              style: const TextStyle(
                fontSize: 10,
                letterSpacing: 1,
                fontWeight: FontWeight.w800,
                color: AppTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 14),
            QrImageView(
              data: token,
              version: QrVersions.auto,
              size: 200,
              backgroundColor: Colors.white,
            ),
            const SizedBox(height: 10),
            Text(
              l10n.the_ground_owner_scans_this_to,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
