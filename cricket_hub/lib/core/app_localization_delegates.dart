import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;

import '../l10n/generated/app_localizations.dart';

/// The localization delegates handed to every `MaterialApp`, in the app and
/// in the tests.
///
/// `AppLocalizations.localizationsDelegates` is not used on purpose. Flutter
/// 3.50.0 and 3.50.1 generate it with the delegates of the old Material
/// library in the SDK, which the widgets of `package:material_ui` do not
/// read: date pickers, tooltips and back buttons would then have no Hindi or
/// Tamil text. Flutter 3.50.2 and later generate the same list as this one.
const List<LocalizationsDelegate<dynamic>> appLocalizationDelegates =
    <LocalizationsDelegate<dynamic>>[
  AppLocalizations.delegate,
  ...GlobalMaterialLocalizations.delegates,
];
