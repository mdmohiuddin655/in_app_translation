import 'dart:ui';

extension TranslationLocale on Locale {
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
