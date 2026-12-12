import '../l10n/generated/app_localizations.dart';

/// Translated labels for values that are stored in Firestore as English text.
///
/// The stored value never changes (every language shares the same document);
/// only what is shown on screen is translated. Anything unknown is shown as it
/// was saved, so older or hand-typed values still appear.

String battingStyleText(AppLocalizations l10n, String value) {
  switch (value.trim().toLowerCase()) {
    case 'right-hand bat':
      return l10n.styleRightHandBat;
    case 'left-hand bat':
      return l10n.styleLeftHandBat;
    default:
      return value;
  }
}

/// True when the saved bowling style means "does not bowl".
bool isNoBowlingStyle(String value) {
  final v = value.trim().toLowerCase();
  return v.isEmpty || v == 'none';
}

String bowlingStyleText(AppLocalizations l10n, String value) {
  switch (value.trim().toLowerCase()) {
    case 'none':
      return l10n.styleBowlNone;
    case 'right-arm fast':
      return l10n.styleRightArmFast;
    case 'right-arm medium':
      return l10n.styleRightArmMedium;
    case 'right-arm off-spin':
      return l10n.styleRightArmOffSpin;
    case 'left-arm fast':
      return l10n.styleLeftArmFast;
    case 'left-arm medium':
      return l10n.styleLeftArmMedium;
    case 'left-arm orthodox':
      return l10n.styleLeftArmOrthodox;
    case 'left-arm leg-spin (chinaman)':
      return l10n.styleLeftArmChinaman;
    default:
      return value;
  }
}

/// "Right-hand bat · Right-arm fast" for a profile header. A player who does
/// not bowl only gets the batting half, instead of "· None".
String playingStyleLine(
  AppLocalizations l10n, {
  required String battingStyle,
  required String bowlingStyle,
}) {
  final parts = <String>[
    if (battingStyle.trim().isNotEmpty) battingStyleText(l10n, battingStyle),
    if (!isNoBowlingStyle(bowlingStyle)) bowlingStyleText(l10n, bowlingStyle),
  ];
  return parts.join('  ·  ');
}

String pitchTypeText(AppLocalizations l10n, String value) {
  switch (value.trim().toLowerCase()) {
    case 'turf':
      return l10n.pitchTurf;
    case 'matting':
      return l10n.pitchMatting;
    case 'concrete':
      return l10n.pitchConcrete;
    default:
      return value;
  }
}

String amenityText(AppLocalizations l10n, String value) {
  switch (value.trim().toLowerCase()) {
    case 'floodlights':
      return l10n.amenityFloodlights;
    case 'pavilion':
      return l10n.amenityPavilion;
    case 'parking':
      return l10n.amenityParking;
    case 'change_room':
      return l10n.amenityChangeRoom;
    case 'cafeteria':
      return l10n.amenityCafeteria;
    case 'drinking_water':
      return l10n.amenityDrinkingWater;
    default:
      return value.replaceAll('_', ' ');
  }
}

/// A ground or umpire listing's `status` field in words.
String listingStatusText(AppLocalizations l10n, String status) {
  switch (status) {
    case 'draft':
      return l10n.lstStatusDraft;
    case 'pending_verification':
      return l10n.lstStatusPending;
    case 'active':
      return l10n.lstStatusActive;
    case 'paused':
      return l10n.lstStatusPaused;
    case 'banned':
      return l10n.lstStatusBanned;
    default:
      return status.replaceAll('_', ' ');
  }
}
