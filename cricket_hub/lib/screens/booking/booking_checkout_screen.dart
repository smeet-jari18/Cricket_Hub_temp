import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/app_constants.dart';
import '../../core/app_theme.dart';
import '../../core/booking_text.dart';
import '../../core/label_text.dart';
import '../../providers/auth_provider.dart';
import '../../services/booking_service.dart';
import '../../services/payment_service.dart';
import 'booking_success_screen.dart';
import 'checkout_args.dart';
import '../../l10n/generated/app_localizations.dart';

/// Order summary + payment method selection + Razorpay trigger.
class BookingCheckoutScreen extends StatefulWidget {
  const BookingCheckoutScreen({super.key, required this.args});

  static const String route = '/bookings/checkout';
  final CheckoutArgs args;

  @override
  State<BookingCheckoutScreen> createState() => _BookingCheckoutScreenState();
}

class _BookingCheckoutScreenState extends State<BookingCheckoutScreen> {
  // razorpay_flutter has no web implementation, so web falls back to Cash on
  // Ground instead of offering a button that can only fail.
  String _paymentMethod = kIsWeb ? 'cod' : 'razorpay'; // 'razorpay' | 'cod'
  String _notes = '';
  bool _processing = false;

  /// The ground owner's display name, read from `users/{ownerUid}` so bookings
  /// don't all say "Ground Owner". Falls back gracefully when the profile
  /// hasn't been filled in.
  String _ownerName = '';

  @override
  void initState() {
    super.initState();
    _resolveOwnerName();
  }

  Future<void> _resolveOwnerName() async {
    final ownerUid = widget.args.ground.ownerUid;
    if (ownerUid.isEmpty) return;
    try {
      final snap =
          await FirebaseFirestore.instance.collection('users').doc(ownerUid).get();
      final name = (snap.data()?['display_name'] ?? '') as String;
      if (!mounted || name.trim().isEmpty) return;
      setState(() => _ownerName = name.trim());
    } catch (_) {
      // Non-fatal: the booking still works with the generic label.
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final args = widget.args;
    // The platform fee is a commission taken out of the owner's payout, not
    // a surcharge: the player pays exactly the slot price, which is also what
    // the server charges (`amount_paise`).
    final total = args.amountPaise;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.confirmBooking)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        children: [
          _section(l10n.bkOrderSummary),
          _orderCard(args),
          const SizedBox(height: 20),
          _section(l10n.bkPaymentMethod),
          RadioGroup<String>(
            groupValue: _paymentMethod,
            onChanged: (v) =>
                setState(() => _paymentMethod = v ?? 'razorpay'),
            child: Column(
              children: [
                _paymentRadio('razorpay', l10n.bkPayOnline, l10n.bkPayOnlineSub,
                    Icons.credit_card_rounded),
                const SizedBox(height: 8),
                _paymentRadio('cod', l10n.bkPayCash, l10n.bkPayCashSub,
                    Icons.payments_outlined),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _section(l10n.bkAddNote),
          TextField(
            minLines: 2,
            maxLines: 4,
            decoration: InputDecoration(hintText: l10n.bkNoteHint),
            onChanged: (v) => setState(() => _notes = v),
          ),
          const SizedBox(height: 20),
          _priceCard(args, total),
          const SizedBox(height: 24),
          Text(
            l10n.cancellationPolicyConsent,
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: AppTheme.textSecondary),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: ElevatedButton(
            onPressed: _processing ? null : _onPay,
            child: _processing
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white))
                : Text(_paymentMethod == 'cod'
                    ? l10n.bkConfirmCash
                    : l10n.bkPayAndBook(rupees(total))),
          ),
        ),
      ),
    );
  }

  Widget _section(String title) => Padding(
        padding: const EdgeInsets.only(bottom: 10, top: 4),
        child: Text(title, style: Theme.of(context).textTheme.titleMedium),
      );

  Widget _orderCard(CheckoutArgs args) {
    final l10n = AppLocalizations.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(args.ground.name,
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 4),
            Text('${args.ground.city} • ${pitchTypeText(l10n, args.ground.pitchType)}',
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: AppTheme.textSecondary)),
            const Divider(height: 24),
            _row(l10n.bkDate, bookingDateText(context, args.dateIso)),
            _row(l10n.bkTime, '${args.slotStart} – ${args.slotEnd}'),
            _row(l10n.bkDuration, durationText(l10n, args.durationMinutes)),
          ],
        ),
      ),
    );
  }

  Widget _priceCard(CheckoutArgs args, int total) {
    final l10n = AppLocalizations.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _priceRow(
              l10n.bkGroundCharges(
                durationText(l10n, args.durationMinutes),
                args.hourlyRate,
              ),
              args.amountPaise,
            ),
            const Divider(height: 24),
            _priceRow(l10n.bkTotalToPay, total, bold: true),
            const SizedBox(height: 8),
            Text(
              l10n.bkFeeIncluded(
                (AppConstants.platformFeePct * 100).round(),
                rupees(args.platformFeePaise),
              ),
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: AppTheme.textSecondary),
            ),
          ],
        ),
      ),
    );
  }

  Widget _priceRow(String label, int paise, {bool bold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(label,
              style: TextStyle(
                fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
                color: bold ? AppTheme.textPrimary : AppTheme.textSecondary,
              )),
        ),
        const SizedBox(width: 12),
        Text(rupees(paise),
            style: TextStyle(
              fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
              fontSize: bold ? 18 : 14,
            )),
      ],
    );
  }

  Widget _paymentRadio(
      String value, String title, String subtitle, IconData icon) {
    // Online payments need the native Razorpay plugin (Android/iOS only).
    final enabled = !(value == 'razorpay' && kIsWeb);
    final isSelected = _paymentMethod == value;
    final dimmed = !enabled;
    return InkWell(
      onTap: enabled ? () => setState(() => _paymentMethod = value) : null,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryContainer : AppTheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppTheme.primary : AppTheme.border,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: isSelected ? AppTheme.primary : AppTheme.textSecondary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: dimmed
                            ? AppTheme.textSecondary
                            : (isSelected ? AppTheme.primary : AppTheme.textPrimary),
                      )),
                  Text(
                      dimmed
                          ? AppLocalizations.of(context).bkOnlineAppOnly
                          : subtitle,
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: AppTheme.textSecondary)),
                ],
              ),
            ),
            // groupValue/onChanged now come from the RadioGroup ancestor.
            // `enabled` keeps the unsupported-on-web option unselectable.
            Radio<String>(
              value: value,
              enabled: enabled,
              activeColor: AppTheme.primary,
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label,
                style:
                    const TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
            const SizedBox(width: 12),
            Flexible(
              child: Text(value,
                  textAlign: TextAlign.end,
                  style: const TextStyle(fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      );

  // ---------------------------------------------------------------------------
  // Payment flow
  // ---------------------------------------------------------------------------

  Future<void> _onPay() async {
    final l10n = AppLocalizations.of(context);
    setState(() => _processing = true);
    final auth = context.read<AuthProvider>();
    final user = auth.appUser;
    if (user == null) {
      _snack(l10n.bkSignInToBook);
      setState(() => _processing = false);
      return;
    }

    final bookingService = context.read<BookingService>();
    final args = widget.args;

    try {
      if (_paymentMethod == 'cod') {
        final bookingId = await bookingService.createCashOnGroundBooking(
          groundId: args.ground.id,
          groundName: args.ground.name,
          ownerUid: args.ground.ownerUid,
          ownerName: _ownerName,
          organizerUid: user.uid,
          organizerName: user.displayName,
          date: args.dateIso,
          slotStart: args.slotStart,
          slotEnd: args.slotEnd,
          durationMinutes: args.durationMinutes,
          amountPaise: args.amountPaise,
          platformFeePaise: args.platformFeePaise,
          notes: _notes,
        );
        if (!mounted) return;
        // Same confirmation screen as an online payment, so the player sees
        // the booking they just made instead of landing back on the calendar.
        Navigator.pushReplacementNamed(
          context,
          BookingSuccessScreen.route,
          arguments: bookingId,
        );
        return;
      }

      // Online (Razorpay)
      final bookingId = await bookingService.createHold(
        groundId: args.ground.id,
        groundName: args.ground.name,
        ownerUid: args.ground.ownerUid,
        ownerName: _ownerName,
        organizerUid: user.uid,
        organizerName: user.displayName,
        date: args.dateIso,
        slotStart: args.slotStart,
        slotEnd: args.slotEnd,
        durationMinutes: args.durationMinutes,
        amountPaise: args.amountPaise,
        platformFeePaise: args.platformFeePaise,
        notes: _notes,
      );

      final order = await bookingService.createRazorpayOrder(bookingId);
      if (!mounted) return;

      final paymentService = context.read<PaymentService>();
      paymentService.initialize();
      final session = paymentService.openCheckout(
        bookingId: bookingId,
        orderId: order['orderId'] as String,
        razorpayKeyId: order['razorpayKeyId'] as String,
        amountInPaise: (order['amountInPaise'] as num).toInt(),
        organizerName: user.displayName.isEmpty
            ? 'CricketHub user'
            : user.displayName,
        organizerEmail:
            context.read<AuthProvider>().firebaseUser?.email ?? '',
        organizerPhone: user.phoneNumber,
        description: l10n.bkRazorpayDescription(args.ground.name),
      );

      final payment = await session.completion;
      if (!mounted) return;
      if (payment.verified) {
        Navigator.pushReplacementNamed(
          context,
          BookingSuccessScreen.route,
          arguments: bookingId,
        );
      } else {
        _snack(
          payment.reason.isEmpty ? l10n.bkPaymentNotCompleted : payment.reason,
        );
      }
    } catch (e) {
      // Says why (slot just taken, time passed, price changed…) instead of a
      // bare "try again" that can never succeed.
      if (mounted) _snack(bookingErrorText(l10n, e));
    } finally {
      if (mounted) setState(() => _processing = false);
    }
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }
}