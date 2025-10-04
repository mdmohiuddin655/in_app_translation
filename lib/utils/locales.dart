import 'dart:ui';

import '../contents/country_language_codes.dart';
import '../contents/rtl_directional_languages.dart';

final kLocales = kCountryLanguageCodes.entries.map((e) {
  return Locale(e.value.split("_").first, e.key);
});

final kFilteredLocales = kLocales.fold(<Locale>[], (a, b) {
  if (a.any((e) => b.languageCode == e.languageCode)) return a;
  return a..add(b);
});

bool isRtlLocale(String languageCode) {
  if (kRtlLocales.contains(languageCode)) return true;
  return false;
}
