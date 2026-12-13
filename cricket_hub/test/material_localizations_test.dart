import 'package:cricket_hub/core/app_localization_delegates.dart';
import 'package:cricket_hub/l10n/generated/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// The Material widgets (date picker, tooltips, dialogs) bring their own
/// words. They only come out in the phone's language when the app hands
/// `MaterialApp` the delegates of `package:material_ui`.
void main() {
  Future<MaterialLocalizations> materialWordsFor(
    WidgetTester tester,
    Locale locale,
  ) async {
    late MaterialLocalizations words;
    await tester.pumpWidget(
      MaterialApp(
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: appLocalizationDelegates,
        home: Builder(
          builder: (context) {
            words = MaterialLocalizations.of(context);
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    return words;
  }

  testWidgets('English keeps the English Material words', (tester) async {
    final words = await materialWordsFor(tester, const Locale('en'));
    expect(words.cancelButtonLabel, 'Cancel');
    expect(words.backButtonTooltip, 'Back');
  });

  for (final code in ['hi', 'ta']) {
    testWidgets('$code gets translated Material words', (tester) async {
      final english = await materialWordsFor(tester, const Locale('en'));
      final cancel = english.cancelButtonLabel;
      final back = english.backButtonTooltip;
      final title = english.datePickerHelpText;

      final words = await materialWordsFor(tester, Locale(code));
      expect(words.cancelButtonLabel, isNot(cancel));
      expect(words.backButtonTooltip, isNot(back));
      expect(words.datePickerHelpText, isNot(title));
    });
  }

  testWidgets('every app language has an app delegate and a Material one',
      (tester) async {
    for (final locale in AppLocalizations.supportedLocales) {
      expect(
        appLocalizationDelegates.where((d) => d.isSupported(locale)).length,
        greaterThanOrEqualTo(3),
        reason: '${locale.languageCode} needs app, Material and widgets text',
      );
    }
  });
}
