import 'package:flutter/widgets.dart';

import '../l10n/app_localizations.dart';

AppLocalizations _current = lookupAppLocalizations(const Locale('zh'));

/// Localizations available to non-widget layers (view models and services).
///
/// The root widget updates this value from [MaterialApp.builder], so calls made
/// from core services and view models always use the active app language.
AppLocalizations get appL10n => _current;

/// Updates the localization instance used by non-widget code.
void setAppLocalizations(AppLocalizations value) {
  _current = value;
}
