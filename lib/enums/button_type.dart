import 'dart:ui';

import '../contents/country_flags.dart';
import '../src/translation.dart';
import '../utils/language.dart';
import '../utils/texture_icons.dart';

enum TranslationButtonType {
  flagOnly,
  nameOnly,
  nameInEnOnly,
  codeOnly,
  flagAndName,
  flagAndNameInEn,
  flagAndCode;

  String _(Language language) {
    final code = language.code.split("_").first.toUpperCase();
    final name = language.nameInNative ?? language.name ?? code;
    final nameInEn = language.name ?? language.nameInNative ?? code;
    final flag = kCountryFlags[language.countryCode] ?? kCountryFlags["US"]!;
    return switch (this) {
      TranslationButtonType.nameOnly => name,
      TranslationButtonType.nameInEnOnly => nameInEn,
      TranslationButtonType.codeOnly => code,
      TranslationButtonType.flagOnly => flag,
      TranslationButtonType.flagAndName => "$flag  $name",
      TranslationButtonType.flagAndNameInEn => "$flag  $nameInEn",
      TranslationButtonType.flagAndCode => "$flag  $code",
    };
  }

  String text(
    Locale locale, {
    bool markAsDefault = false,
    TextureIcons selectedIcon = TextureIcons.none,
  }) {
    String value = _(
      Language.fromCode(locale.languageCode, locale.countryCode),
    );
    if (markAsDefault && Translation.i.defaultLocale == locale) {
      value = "$value (Default)";
    }
    if (!selectedIcon.isNone && Translation.i.locale == locale) {
      value = "$value ${selectedIcon.icon}";
    }
    return value;
  }
}
