import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../core/app_theme.dart';
import '../../core/booking_text.dart';
import '../../models/booking_model.dart';
import '../../services/booking_service.dart';
import '../home/main_shell.dart';
import 'booking_detail_screen.dart';
import '../../l10n/generated/app_localizations.dart';

/// Booking confirmation screen with QR code + action buttons.
class BookingSuccessScreen extends StatelessWidget {
  const BookingSuccessScreen({super.key, required this.bookingId});

  static const String route = '/bookings/success';
  final String bookingId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.booking),
        automaticallyImplyLeading: false,
      ),
      body: StreamBuilder<Booking?>(
        stream: context.read<BookingService>().bookingStream(bookingId),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final booking = snapshot.data!;

          if (!booking.isConfirmed && !booking.isPendingPayment) {
            return _pending(context, booking);
          }

          return _content(context, booking);
        },
      ),
    );
  }

  Widget _content(BuildContext context, Booking booking) {
    final l10n = AppLocalizations.of(context);
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const SizedBox(height: 16),
        const _SuccessHero(),
        const SizedBox(height: 20),
        Text(
          booking.isPendingPayment ? l10n.bkSlotReserved : l10n.booking_confirmed,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 4),
        Text(
          booking.isPendingPayment ? l10n.bkSuccessCash : l10n.bkSuccessQr,
          textAlign: TextAlign.center,
          style: Theme.of(context)
              .textTheme
              .bodyMedium
              ?.copyWith(color: AppTheme.textSecondary),
        ),
        const SizedBox(height: 24),
        if (booking.hasQrCode) _qrCard(booking),
        const SizedBox(height: 24),
        _detailsCard(context, booking),
        const SizedBox(height: 24),
        _actionsRow(context, booking),
        const SizedBox(height: 16),
        OutlinedButton(
          onPressed: () {
            Navigator.pushNamedAndRemoveUntil(
                context, MainShell.route, (_) => false);
          },
          child: Text(l10n.back_to_home),
        ),
      ],
    );
  }

  Widget _qrCard(Booking booking) {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.border),
        ),
        child: Column(
          children: [
            QrImageView(
              data: booking.qrToken!,
              version: QrVersions.auto,
              size: 220,
              backgroundColor: Colors.white,
              eyeStyle: const QrEyeStyle(
                eyeShape: QrEyeShape.square,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              booking.id,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                letterSpacing: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailsCard(BuildContext context, Booking booking) {
    final l10n = AppLocalizations.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              booking.resourceName,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            _detail(l10n.bkDate, bookingDateText(context, booking.date)),
            _detail(l10n.bkTime, '${booking.slotStart} – ${booking.slotEnd}'),
            _detail(
              l10n.bkDuration,
              durationText(l10n, booking.durationMinutes),
            ),
            _detail(
              booking.isPendingPayment ? l10n.bkAmountDue : l10n.total,
              booking.amountDisplay,
            ),
            _detail(l10n.bkStatus, bookingStatusText(l10n, booking.status)),
          ],
        ),
      ),
    );
  }

  Widget _detail(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 13,
            ),
          ),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  /// Only actions that really do something: open the booking, or copy its
  /// details to paste into a chat with the team.
  Widget _actionsRow(BuildContext context, Booking booking) {
    final l10n = AppLocalizations.of(context);
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => Navigator.pushNamed(
              context,
              BookingDetailScreen.route,
              arguments: booking,
            ),
            icon: const Icon(Icons.receipt_long_rounded, size: 16),
            label: Text(l10n.bkViewBooking),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () async {
              final messenger = ScaffoldMessenger.of(context);
              final text = [
                booking.resourceName,
                '${bookingDateText(context, booking.date)} · '
                    '${booking.slotStart} – ${booking.slotEnd}',
                booking.amountDisplay,
              ].where((line) => line.isNotEmpty).join('\n');
              await Clipboard.setData(ClipboardData(text: text));
              messenger.showSnackBar(
                SnackBar(content: Text(l10n.bkDetailsCopied)),
              );
            },
            icon: const Icon(Icons.copy_rounded, size: 16),
            label: Text(l10n.bkCopyDetails),
          ),
        ),
      ],
    );
  }

  Widget _pending(BuildContext context, Booking booking) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.hourglass_top_rounded,
              size: 56,
              color: AppTheme.primary,
            ),
            const SizedBox(height: 12),
            Text(
              l10n.booking_is_processing,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 4),
            Text(
              l10n.bookingStatusLabel(
                bookingStatusText(l10n, booking.status),
              ),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _SuccessHero extends StatelessWidget {
  const _SuccessHero();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 96,
        height: 96,
        decoration: const BoxDecoration(
          color: AppTheme.primaryContainer,
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.check_rounded,
          size: 64,
          color: AppTheme.primary,
        ),
      ),
    );
  }
}