import '../l10n/generated/app_localizations.dart';

/// Turns the fixed English messages of the pure form validators
/// (`validateGroundName`, `validateUmpireHourly`, `PhotoRules.validate`, …)
/// into the app language.
///
/// The validators stay plain functions with no `BuildContext`, so they keep
/// their unit tests; a form wraps them as
/// `validator: (v) => formErrorText(l10n, validateGroundName(v))`.
/// A message this file does not know is shown unchanged.
String? formErrorText(AppLocalizations l10n, String? message) {
  if (message == null) return null;
  switch (message) {
    case 'Name is required.':
      return l10n.frmNameRequired;
    case 'Keep it under 60 characters.':
      return l10n.frmUnder60;
    case 'Keep it under 80 characters.':
      return l10n.frmUnder80;
    case 'Keep it under 200 characters.':
      return l10n.frmUnder200;
    case 'Enter a whole number.':
      return l10n.frmWholeNumber;
    case 'Between 0 and 60 years.':
      return l10n.frmYearsRange;
    case 'Hourly rate must be more than 0.':
      return l10n.frmHourlyPositive;
    case 'That looks too high.':
      return l10n.frmTooHigh;
    case 'Cannot be negative.':
      return l10n.frmNotNegative;
    case 'Ground name is required.':
      return l10n.frmGroundNameRequired;
    case 'At least 3 characters.':
      return l10n.frmMin3;
    case 'Address is required.':
      return l10n.frmAddressRequired;
    case 'Enter a whole number of rupees.':
      return l10n.frmWholeRupees;
    case 'Must be more than 0.':
      return l10n.frmMoreThanZero;
    case 'Closing time must be after opening.':
      return l10n.frmCloseAfterOpen;
    case 'Only images can be uploaded.':
      return l10n.frmOnlyImages;
    case 'That file is empty.':
      return l10n.frmFileEmpty;
  }
  final slot = RegExp(r'^Leave room for at least one (\d+)-minute slot\.$')
      .firstMatch(message);
  if (slot != null) return l10n.frmRoomForSlot(int.parse(slot.group(1)!));
  final photo =
      RegExp(r'^Photo is ([\d.]+)MB — the limit is 5MB\.$').firstMatch(message);
  if (photo != null) return l10n.frmPhotoTooBig(photo.group(1)!);
  return message;
}
