import 'package:cricket_hub/core/form_error_text.dart';
import 'package:cricket_hub/core/label_text.dart';
import 'package:cricket_hub/l10n/generated/app_localizations.dart';
import 'package:cricket_hub/screens/owner/owner_edit_ground_screen.dart';
import 'package:cricket_hub/screens/umpire/umpire_edit_screen.dart';
import 'package:cricket_hub/services/storage_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

/// Regression cover for the language bugs found in the tester pass (L1, N2):
/// values saved in English and validator messages must be shown translated.

void main() {
  final en = lookupAppLocalizations(const Locale('en'));
  final hi = lookupAppLocalizations(const Locale('hi'));
  final ta = lookupAppLocalizations(const Locale('ta'));

  group('formErrorText', () {
    // Every message the pure validators can return.
    final messages = <String?>[
      validateGroundName(''),
      validateGroundName('ab'),
      validateGroundName('x' * 81),
      validateGroundAddress(''),
      validateGroundAddress('x' * 201),
      validateGroundPrice('abc'),
      validateGroundPrice('0'),
      validateGroundPrice('-1', allowZero: true),
      validateGroundPrice('900000'),
      validateGroundHours(
        open: const TimeOfDay(hour: 10, minute: 0),
        close: const TimeOfDay(hour: 9, minute: 0),
        slotMinutes: 60,
      ),
      validateGroundHours(
        open: const TimeOfDay(hour: 10, minute: 0),
        close: const TimeOfDay(hour: 10, minute: 30),
        slotMinutes: 60,
      ),
      validateUmpireName(''),
      validateUmpireName('x' * 61),
      validateUmpireExperience('abc'),
      validateUmpireExperience('99'),
      validateUmpireHourly('0'),
      validateUmpireHourly('900000'),
      validateUmpireDay('-5'),
      PhotoRules.validate(sizeBytes: 0, contentType: 'image/png'),
      PhotoRules.validate(
          sizeBytes: 7 * 1024 * 1024, contentType: 'image/png'),
      PhotoRules.validate(sizeBytes: 10, contentType: 'application/pdf'),
    ];

    test('every validator message has a Hindi and a Tamil version', () {
      for (final message in messages) {
        expect(message, isNotNull);
        expect(formErrorText(hi, message), isNot(message),
            reason: 'no Hindi text for "$message"');
        expect(formErrorText(ta, message), isNot(message),
            reason: 'no Tamil text for "$message"');
      }
    });

    test('numbers inside a message are carried over', () {
      expect(
        formErrorText(hi, 'Leave room for at least one 90-minute slot.'),
        contains('90'),
      );
      expect(
        formErrorText(hi, 'Photo is 7.0MB — the limit is 5MB.'),
        contains('7.0'),
      );
    });

    test('a valid field and an unknown message pass through', () {
      expect(formErrorText(hi, null), isNull);
      expect(formErrorText(hi, 'Something new'), 'Something new');
    });
  });

  group('labels for values saved in English', () {
    test('a player who does not bowl gets no "· None" in the profile line',
        () {
      final line = playingStyleLine(en,
          battingStyle: 'Right-hand Bat', bowlingStyle: 'None');
      expect(line, isNot(contains('None')));
      expect(line, isNot(contains('·')));
    });

    test('batting and bowling styles are joined when both exist', () {
      final line = playingStyleLine(hi,
          battingStyle: 'Left-hand Bat', bowlingStyle: 'Right-arm Fast');
      expect(line, contains(hi.styleLeftHandBat));
      expect(line, contains(hi.styleRightArmFast));
    });

    test('pitch type, amenity and listing status are translated', () {
      expect(pitchTypeText(hi, 'turf'), hi.pitchTurf);
      expect(amenityText(ta, 'change_room'), ta.amenityChangeRoom);
      expect(listingStatusText(hi, 'pending_verification'),
          hi.lstStatusPending);
    });

    test('an unknown value is shown readable, never with an underscore', () {
      expect(amenityText(en, 'bowling_machine'), 'bowling machine');
      expect(listingStatusText(en, 'on_hold'), isNot(contains('_')));
      expect(pitchTypeText(en, 'Astro'), 'Astro');
    });
  });

  group('counts read naturally', () {
    test('singular and plural', () {
      expect(en.oversCount(1), '1 over');
      expect(en.oversCount(20), '20 overs');
      expect(en.countMatches(1), isNot(contains('matches')));
    });
  });
}
