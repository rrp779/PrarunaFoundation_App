import 'package:flutter/material.dart';
import 'package:prarunafoundation_new_app/l10n/app_localizations.dart';
import 'package:prarunafoundation_new_app/common/data/app_language.dart';
import 'package:prarunafoundation_new_app/locator.dart';

AppLocalizations get appText {
  return lookupAppLocalizations(Locale(locator<AppLanguage>().currentLanguage));
}
