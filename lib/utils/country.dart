import '../contents/country_codes_in_iso3.dart';
import '../contents/country_currency_codes.dart';
import '../contents/country_currency_names_in_english.dart';
import '../contents/country_currency_names_in_native.dart';
import '../contents/country_currency_symbols.dart';
import '../contents/country_flags.dart';
import '../contents/country_language_codes.dart';
import '../contents/country_names_in_english.dart';
import '../contents/country_names_in_native.dart';
import '../contents/country_nationalities_in_english.dart';
import '../contents/country_nationalities_in_native.dart';
import '../contents/country_phone_codes.dart';
import '../contents/language_names_in_english.dart';
import '../contents/language_names_in_native.dart';
import '../contents/language_numerical_digits.dart';

/// List of all countries initialized from English names.
final kCountries = kCountryNamesInEnglish.keys.map(Country.fromCode);

/// A class representing country-related information, including codes, currencies,
/// flags, languages, names, nationalities, and phone codes.
class Country {
  final String code;
  final String? codeInIso3;
  final String? currencyCode;
  final String? currencyName;
  final String? currencyNameInNative;
  final String? currencySymbol;
  final String? flag;
  final String? languageCode;
  final String? languageName;
  final String? languageNameInNative;
  final String? languageNumericalDigits;
  final String? name;
  final String? nameInNative;
  final String? nationality;
  final String? nationalityInNative;
  final String? phoneCode;

  const Country._(
    this.code, {
    this.codeInIso3,
    this.currencyCode,
    this.currencyName,
    this.currencyNameInNative,
    this.currencySymbol,
    this.flag,
    this.languageCode,
    this.languageName,
    this.languageNameInNative,
    this.languageNumericalDigits,
    this.name,
    this.nameInNative,
    this.nationality,
    this.nationalityInNative,
    this.phoneCode,
  });

  /// Factory constructor to create a [Country] from a 2-letter country code.
  /// Optionally specify a language code.
  factory Country.fromCode(String code, [String? languageCode]) {
    code = code.toUpperCase();
    languageCode ??= kCountryLanguageCodes[code];
    languageCode = languageCode?.toLowerCase();

    // Special handling for Chinese variants
    if (["CN", "TW"].contains(code)) {
      languageCode = "zh_$code";
    }

    return Country._(
      code,
      codeInIso3: kCountryCodesInIso3[code],
      currencyCode: kCountryCurrencyCodes[code],
      currencyName: kCountryCurrencyNamesInEnglish[code],
      currencyNameInNative: kCountryCurrencyNamesInNative[code],
      currencySymbol: kCountryCurrencySymbols[code],
      flag: kCountryFlags[code],
      languageCode: languageCode,
      languageName: kLanguageNamesInEnglish[languageCode],
      languageNameInNative: kLanguageNamesInNative[languageCode],
      languageNumericalDigits: kDigits[languageCode],
      name: kCountryNamesInEnglish[code],
      nameInNative: kCountryNamesInNative[code],
      nationality: kCountryNationalitiesInEnglish[code],
      nationalityInNative: kCountryNationalitiesInNative[code],
      phoneCode: kCountryPhoneCodes[code],
    );
  }

  /// Attempts to parse a locale string (e.g., `"en_US"`) into a [Country] instance.
  static Country? tryParse(String locale) {
    if (locale.trim().isEmpty) return null;
    List<String> codes = [];
    if (locale.contains("_")) {
      codes = locale.split("_");
    } else if (locale.contains("-")) {
      codes = locale.split("-");
    }
    if (codes.length != 2) return null;
    return Country.fromCode(codes[1], codes[0]);
  }

  /// Returns the locale representation of the country.
  String get locale => "${languageCode}_$code";

  /// Search country by code or name.
  bool searchCountry(String query) {
    if (query.startsWith("+")) query = query.replaceAll("+", "").trim();
    final name = this.name ?? "";
    return code.toLowerCase().startsWith(query.toLowerCase()) ||
        name.toLowerCase().startsWith(query.toLowerCase());
  }

  /// Search country by currency code or name.
  bool searchCurrency(String query) {
    if (query.startsWith("+")) query = query.replaceAll("+", "").trim();
    final currencyCode = this.currencyCode ?? "";
    final currencyName = this.currencyName ?? "";
    return currencyCode.toLowerCase().startsWith(query.toLowerCase()) ||
        currencyName.toLowerCase().startsWith(query.toLowerCase());
  }

  /// Search country by language code, name, or country name.
  bool searchLanguage(String query) {
    if (query.startsWith("+")) query = query.replaceAll("+", "").trim();
    final languageCode = this.languageCode ?? "";
    final languageName = this.languageName ?? "";
    final name = this.name ?? "";
    return languageCode.toLowerCase().startsWith(query.toLowerCase()) ||
        languageName.toLowerCase().startsWith(query.toLowerCase()) ||
        name.toLowerCase().startsWith(query.toLowerCase());
  }

  /// Search country by phone code, country code, or name.
  bool searchPhone(String query) {
    if (query.startsWith("+")) query = query.replaceAll("+", "").trim();
    final phoneCode = this.phoneCode ?? "";
    final name = this.name ?? "";
    return phoneCode.toLowerCase().startsWith(query.toLowerCase()) ||
        code.toLowerCase().startsWith(query.toLowerCase()) ||
        name.toLowerCase().startsWith(query.toLowerCase());
  }

  /// Returns a `Map` of all fields for serialization or comparison.
  Map<String, dynamic> get source {
    return {
      "code": code,
      "codeInIso3": codeInIso3,
      "currencyCode": currencyCode,
      "currencyName": currencyName,
      "currencyNameInNative": currencyNameInNative,
      "currencySymbol": currencySymbol,
      "flag": flag,
      "languageCode": languageCode,
      "languageName": languageName,
      "languageNameInNative": languageNameInNative,
      "languageNumericalDigits": languageNumericalDigits,
      "name": name,
      "nameInNative": nameInNative,
      "nationality": nationality,
      "nationalityInNative": nationalityInNative,
      "phoneCode": phoneCode,
    };
  }

  @override
  int get hashCode => source.hashCode;

  @override
  bool operator ==(Object other) => other is Country && other.source == source;

  @override
  String toString() => "$Country($source)";
}
