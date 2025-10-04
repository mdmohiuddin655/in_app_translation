import 'dart:ui';

/// Extension on [Locale] to provide formatted language codes
/// suitable for translation or localization keys.
extension TranslationLocale on Locale {
  /// Returns a formatted language code, optionally including a country code.
  ///
  /// Special handling for Chinese ("zh") locales:
  /// If the country code is missing, it defaults to "CN".
  ///
  /// Examples:
  /// ```dart
  /// Locale('en', 'US').formatedLanguageCode; // "en"
  /// Locale('zh').formatedLanguageCode;       // "zh_CN"
  /// Locale('zh', 'TW').formatedLanguageCode; // "zh_TW"
  /// ```
  String get formatedLanguageCode {
    String l = languageCode;
    if (l == "zh") {
      String? c = countryCode?.toUpperCase();
      if (c == null || c.isEmpty) c = "CN";
      l = "${l}_$c";
    }
    return l;
  }
}
