import 'dart:ui';

import '../contents/language_names_in_english.dart';
import '../contents/language_names_in_native.dart';
import '../contents/language_numerical_digits.dart';

/// List of all languages initialized from English names.
final kLanguages = kLanguageNamesInEnglish.keys.map(Language.fromCode);

/// A class representing a language, including its code, optional country code,
/// numerical digits, and names in English and native scripts.
class Language {
  /// ISO language code, possibly including a country code suffix (e.g., `"zh_CN"`).
  final String code;

  /// Optional ISO country code associated with the language.
  final String? countryCode;

  /// The numerical digits used for the language.
  final String? digits;

  /// Language name in English.
  final String? name;

  /// Language name in its native script.
  final String? nameInNative;

  const Language._(
    this.code, {
    this.countryCode,
    this.digits,
    this.name,
    this.nameInNative,
  });

  /// Factory constructor to create a [Language] from a code.
  /// Handles Chinese (`zh`) variants for `"CN"` and `"TW"`.
  factory Language.fromCode(String code, [String? countryCode]) {
    if (code.startsWith("zh")) {
      countryCode ??= code.split("_").elementAtOrNull(1);
      countryCode = countryCode?.toUpperCase();
      countryCode = ["CN", "TW"].contains(countryCode) ? countryCode : "CN";
      code = "${code}_$countryCode";
    }

    return Language._(
      code,
      countryCode: countryCode,
      digits: kDigits[code] ?? kLanguageDefaultNumericalDigits,
      name: kLanguageNamesInEnglish[code],
      nameInNative: kLanguageNamesInNative[code],
    );
  }

  /// Attempts to parse a locale string (e.g., `"en_US"`) into a [Language].
  static Language? tryParse(String locale) {
    if (locale.trim().isEmpty) return null;
    List<String> codes = [locale];
    if (locale.contains("_")) {
      codes = locale.split("_");
    } else if (locale.contains("-")) {
      codes = locale.split("-");
    }
    if (codes.isEmpty) return null;
    final lc = codes.first;
    final cc = codes.length == 2 ? codes.last : null;
    return Language.fromCode(lc, cc);
  }

  /// Returns the full locale string combining language and country codes.
  String get locale => "${code}_$countryCode";

  /// Search the language by code, English name, native name, or country code.
  bool search(String query) {
    final name = this.name ?? "";
    final nameInNative = this.nameInNative ?? "";
    final countryCode = this.countryCode ?? "";
    return code.toLowerCase().startsWith(query.toLowerCase()) ||
        name.toLowerCase().startsWith(query.toLowerCase()) ||
        nameInNative.toLowerCase().startsWith(query.toLowerCase()) ||
        countryCode.toLowerCase().startsWith(query.toLowerCase());
  }

  /// Returns a map representation of the language object.
  Map<String, dynamic> get source {
    return {
      "code": code,
      "countryCode": countryCode,
      "digits": digits,
      "name": name,
      "nameInNative": nameInNative,
    };
  }

  @override
  int get hashCode => source.hashCode;

  @override
  bool operator ==(Object other) => other is Language && other.source == source;

  @override
  String toString() => "$Language($source)";
}

/// Extension helper for [Locale] to easily get [Language] objects.
extension LanguageHelper on Locale {
  /// Get the [Language] object for this locale.
  Language get language => Language.fromCode(languageCode, countryCode);

  /// Get the English name of the language.
  String? get name => language.name;

  /// Get the native name of the language.
  String? get nativeName => language.nameInNative;
}
