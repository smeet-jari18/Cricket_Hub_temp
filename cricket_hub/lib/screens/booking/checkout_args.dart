import '../../core/app_constants.dart';
import '../../models/ground_model.dart';

/// Argument bundle passed to BookingCheckoutScreen — precomputed by the
/// calendar / detail screen so the checkout doesn't have to query again.
class CheckoutArgs {
  const CheckoutArgs({
    required this.ground,
    required this.dateIso,
    required this.slotStart,
    required this.slotEnd,
    required this.amountPaise,
    required this.platformFeePaise,
    required this.durationMinutes,
    required this.hourlyRate,
  });

  final Ground ground;
  final String dateIso;
  final String slotStart;
  final String slotEnd;
  final int amountPaise;
  final int platformFeePaise;

  /// Length of the whole booking — every picked slot, not just one.
  final int durationMinutes;

  /// ₹ per hour on [dateIso] (weekday or weekend rate).
  final int hourlyRate;

  /// Build CheckoutArgs from a Ground + date + slot.
  factory CheckoutArgs.forSlot({
    required Ground ground,
    required String dateIso,
    required String slotStart,
    required String slotEnd,
  }) {
    final hourlyRate = ground.hourlyRateFor(DateTime.parse(dateIso));
    final amountPaise =
        (hourlyRate * 100 * ground.slotDurationMinutes / 60).round();
    final platformFeePaise = (amountPaise * AppConstants.platformFeePct).round();
    return CheckoutArgs(
      ground: ground,
      dateIso: dateIso,
      slotStart: slotStart,
      slotEnd: slotEnd,
      amountPaise: amountPaise,
      platformFeePaise: platformFeePaise,
      durationMinutes: ground.slotDurationMinutes,
      hourlyRate: hourlyRate,
    );
  }
}