import 'dart:ui';

import '../contents/country_language_codes.dart';
import '../contents/rtl_directional_languages.dart';

/// List of all locales generated from country-language mapping.
/// Each entry uses the language code from the mapping and the country code as the locale's country.
final kLocales = kCountryLanguageCodes.entries.map((e) {
  return Locale(e.value.split("_").first, e.key);
});

/// Filters [kLocales] to include only the first occurrence of each language code.
/// This prevents duplicate language entries across different countries.
final kFilteredLocales = kLocales.fold(<Locale>[], (a, b) {
  if (a.any((e) => b.languageCode == e.languageCode)) return a;
  return a..add(b);
});

/// Checks if a given language code is an RTL (Right-To-Left) language.
///
/// Example:
/// ```dart
/// isRtlLocale("ar"); // true
/// isRtlLocale("en"); // false
/// ```
bool isRtlLocale(String languageCode) {
  return kRtlLocales.contains(languageCode);
}
