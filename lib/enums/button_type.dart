import 'dart:ui';

import '../contents/country_flags.dart';
import '../src/translation.dart';
import '../utils/language.dart';
import '../utils/texture_icons.dart';

/// Defines the visual representation of a `TranslationButton`.
///
/// This enum controls how a language/locale is displayed, e.g.,
/// showing only the flag, only the name, code, or combinations.
///
/// Common use in UI for selecting languages.
enum TranslationButtonType {
  /// Display only the country flag emoji (e.g., "🇺🇸").
  flagOnly,

  /// Display the language name in its native form.
  nameOnly,

  /// Display the language name in English.
  nameInEnOnly,

  /// Display only the language code (e.g., "EN").
  codeOnly,

  /// Display both flag and native name (e.g., "🇺🇸  English").
  flagAndName,

  /// Display both flag and English name (e.g., "🇺🇸  English").
  flagAndNameInEn,

  /// Display both flag and code (e.g., "🇺🇸  EN").
  flagAndCode;

  /// Returns the display string for a given [Language] object
  /// according to the selected [TranslationButtonType].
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

  /// Returns the text to display for a given [Locale].
  ///
  /// Additional options:
  /// - `markAsDefault`: Adds "(Default)" if this locale is the app default.
  /// - `selectedIcon`: Appends a custom icon if this locale is selected.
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
