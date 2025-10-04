import 'dart:ui';

import '../src/translation.dart';

/// Extension on [String] to provide translation and localization helpers.
extension TranslationStringHelper on String {
  /// Synchronously translates the string using the current locale.
  ///
  /// Example:
  /// ```dart
  /// "hello".tr; // "Hola" if locale is 'es'
  /// ```
  String get tr => Translation.tr(this);

  /// Asynchronously translates the string for a specific [locale].
  ///
  /// Returns the original string if translation is not available.
  ///
  /// Example:
  /// ```dart
  /// await "hello".trAsync(Locale('es')); // "Hola"
  /// ```
  Future<String> trAsync([Locale? locale]) {
    return Translation.translate(this, locale).then((value) => value ?? this);
  }

  /// Translates the string with number formatting applied.
  ///
  /// Example:
  /// ```dart
  /// "1000".trNumber; // "1,000" or localized number format
  /// ```
  String get trNumber => trWithOption(applyNumber: true, applyRtl: true);

  /// Localizes the string using translation options.
  ///
  /// Example:
  /// ```dart
  /// "hello".lt; // Localized version of "hello"
  /// ```
  String get lt => trWithOption();

  /// Translates the string with optional customization.
  ///
  /// [name] and [defaultValue] allow specifying translation context or fallback.
  /// [replace] is a function to replace parts of the string.
  /// [applyNumber] formats numbers in the string.
  /// [applyRtl] applies right-to-left formatting if needed.
  /// [applyTranslator] enables auto-translation when true.
  String trWithOption({
    String? name,
    String? defaultValue,
    String Function(String)? replace,
    bool applyNumber = false,
    bool applyRtl = false,
    bool applyTranslator = true,
  }) {
    return Translation.localize(
      this,
      name: name,
      defaultValue: defaultValue,
      replace: replace,
      applyNumber: applyNumber,
      applyRtl: applyRtl,
      applyTranslator: applyTranslator,
    );
  }
}

/// Extension on [num] to provide localized number formatting helpers.
extension TranslationNumberHelper on num {
  /// Returns the number formatted according to the current locale.
  ///
  /// Example:
  /// ```dart
  /// 1000.trNumber; // "1,000" or localized format
  /// ```
  String get trNumber => trNumWithOption();

  /// Returns the number formatted with optional right-to-left formatting.
  String trNumWithOption({bool applyRtl = true}) {
    return Translation.trNum(toString(), applyRtl: applyRtl);
  }
}
