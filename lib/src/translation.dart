import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:in_app_remote/remote.dart';
import 'package:in_app_translator/in_app_translator.dart';

import '../contents/language_numerical_digits.dart';
import '../contents/rtl_directional_languages.dart';
import '../extensions/locale.dart';
import '../utils/map_reader.dart';
import '../utils/text_replacer.dart';
import 'delegate.dart';

/// Default translation keys
const kDefaultTranslationName = "translations";
const kDefaultTranslationPath = "localizations";

/// A singleton class for managing translations and locale in-app.
///
/// Handles loading translation data, locale changes, number formatting,
/// right-to-left support, and optional auto-translation via a [Translator].
class Translation extends Remote<TranslationDelegate> {
  Translation._();

  static Translation? _i;

  /// Singleton instance of [Translation].
  static Translation get i => _i ??= Translation._();

  // ---------------------------------------------------------------------------
  // INITIAL PART
  // ---------------------------------------------------------------------------

  bool _logThrowEnabled = kDebugMode;

  String _defaultPath = kDefaultTranslationPath;
  Translator? _translator;

  /// Access to the optional translator instance.
  Translator? get translator => _translator;

  bool _autoTranslateEnable = false;

  /// Checks whether auto-translate is enabled.
  bool get autoTranslateEnable => _translator != null && _autoTranslateEnable;

  set autoTranslateEnable(bool value) => _autoTranslateEnable = value;

  /// Initialize the translation system.
  ///
  /// Can optionally provide delegate, translator, paths, and supported locales.
  static Future<void> init({
    String? name,
    TranslationDelegate? delegate,
    TranslatorDelegate? translator,
    Set<String>? paths,
    Set<String>? symmetricPaths,
    bool connected = false,
    bool lazy = false,
    bool logThrowEnabled = kDebugMode,
    bool listening = true,
    bool showLogs = true,
    bool autoTranslateMode = true,
    VoidCallback? onReady,
    String defaultPath = kDefaultTranslationPath,
    Object? locale,
    Object? defaultLocale,
    Object? fallbackLocale,
    Iterable? supportedLocales,
  }) async {
    i._logThrowEnabled = logThrowEnabled;
    i._defaultPath = defaultPath;
    i.defaultLocaleOrNull = parseLocale(
      defaultLocale ?? await delegate?.defaultLocale,
    );
    i.fallbackLocaleOrNull = parseLocale(fallbackLocale);
    i.localeOrNull = parseLocale(locale);
    i._supportedLocales = parseLocales(supportedLocales);
    i._autoTranslateEnable = autoTranslateMode;
    await i.initialize(
      name: name ?? kDefaultTranslationName,
      connected: connected,
      delegate: delegate,
      paths: {defaultPath, if (paths != null) ...paths},
      symmetricPaths: {
        defaultPath,
        if (symmetricPaths != null) ...symmetricPaths,
      },
      lazy: lazy,
      logThrowEnabled: logThrowEnabled,
      listening: listening,
      showLogs: showLogs,
      onReady: () {
        if (translator != null) {
          i._translator = Translator.create(
            defaultLocale: i.locale,
            fallbackLocale: i.fallbackLocale,
            delegate: translator,
          );
        }
        if (onReady != null) onReady();
      },
    );
  }

  // ---------------------------------------------------------------------------
  // LOCALE PART
  // ---------------------------------------------------------------------------

  Locale? defaultLocaleOrNull;

  /// The app’s default locale, falling back to [fallbackLocale].
  Locale get defaultLocale => defaultLocaleOrNull ?? fallbackLocale;

  set defaultLocale(Locale? value) {
    if (value == null) return;
    if (value.toString() == defaultLocaleOrNull.toString()) return;
    defaultLocaleOrNull = value;
    notifyListeners();
  }

  Locale? fallbackLocaleOrNull;

  /// The fallback locale, defaulting to `en_US`.
  Locale get fallbackLocale {
    return fallbackLocaleOrNull ?? Locale("en", "US");
  }

  Locale? localeOrNull;

  /// The currently active locale.
  Locale get locale => localeOrNull ?? defaultLocale;

  set locale(Locale? value) {
    if (value == null) return;
    if (value.toString() == localeOrNull.toString()) return;
    localeOrNull = value;
    notifyListeners();
    if (delegate == null) return;
    delegate!.changed(value);
  }

  Iterable<Locale> _supportedLocales = [];

  /// List of supported locales.
  Iterable<Locale> get supportedLocales {
    if (_supportedLocales.isEmpty) return [locale];
    return _supportedLocales;
  }

  set supportedLocales(Iterable? values) {
    _supportedLocales = parseLocales(values);
    notifyListeners();
  }

  /// Returns the formatted language code, e.g., `en_US` or `zh_CN`.
  static String get languageCode {
    return (i.localeOrNull ?? i.defaultLocale).formatedLanguageCode;
  }

  /// Determines the text direction based on current locale.
  static TextDirection get textDirection {
    final locale = i.localeOrNull ?? i.defaultLocaleOrNull;
    if (kRtlLocales.contains(locale?.languageCode)) return TextDirection.rtl;
    return TextDirection.ltr;
  }

  /// Converts input to [Locale].
  static Locale? parseLocale(Object? locale) {
    if (locale is Locale) return locale;
    if (locale is! String || locale.isEmpty) return null;
    List<String> codes = locale.split("_");
    if (codes.isEmpty) codes = locale.split("-");
    if (codes.isEmpty) return null;
    String? countryCode = codes.length == 2 ? codes.last : null;
    return Locale(codes.first, countryCode);
  }

  /// Converts iterable of locale-like objects to [Locale] instances.
  static Iterable<Locale> parseLocales(Iterable? values) {
    if (values == null || values.isEmpty) return [];
    final locales = values.map(parseLocale).whereType<Locale>();
    return locales;
  }

  /// Changes the current locale.
  static void changeLocale(Object? value) {
    Translation.i.locale = parseLocale(value);
    Translation.i._translator?.locale = i.locale;
  }

  /// Changes the current locale.
  static Future<void> downloadLocale(
    Object? locale, {
    bool changeLocale = true,
    ValueChanged<double>? onProgress,
  }) async {
    final l = parseLocale(locale);
    if (l == null || l == i.locale || i._translator == null) return;
    i._translator?.translateAll(
      l,
      changeLocale: changeLocale,
      onProgress: onProgress,
    );
    if (changeLocale) i.locale = l;
  }

  /// Changes the default locale.
  static void changeDefaultLocale(Object? value) {
    Translation.i.defaultLocale = parseLocale(value);
  }

  /// Updates the list of supported locales.
  static void changeSupportedLocales(Iterable value) {
    Translation.i.supportedLocales = value;
  }

  /// Prompts the user to select a locale using the delegate.
  static void selectLocale(BuildContext context, [String? reason]) async {
    try {
      if (i.delegate == null) return null;
      final locale = await i.delegate!.select(context, reason);
      if (locale == null) return null;
      changeLocale(locale);
    } catch (msg) {
      if (i._logThrowEnabled) rethrow;
      i.log(msg);
    }
  }

  /// Returns the selected locale from the delegate without changing current locale.
  static Future<Locale?> showLocales(
    BuildContext context, [
    String? reason,
  ]) async {
    try {
      if (i.delegate == null) return null;
      return i.delegate!.select(context, reason);
    } catch (msg) {
      if (i._logThrowEnabled) rethrow;
      i.log(msg);
      return null;
    }
  }

  // ---------------------------------------------------------------------------
  // TRANSLATION PART
  // ---------------------------------------------------------------------------

  /// Finds a value in a map according to the current locale or fallback.
  ///
  /// It first looks for the full locale (e.g., "en_US"), then the language code only (e.g., "en").
  /// If [fallback] is true, it will try the fallback locale similarly.
  Object? _f(Map data, bool fallback) {
    String? code = locale.toString();
    if (data.containsKey(code)) return data[code];

    code = locale.languageCode;
    if (data.containsKey(code)) return data[code];

    if (!fallback) return null;

    code = fallbackLocale.toString();
    if (data.containsKey(code)) return data[code];

    code = fallbackLocale.languageCode;
    if (data.containsKey(code)) return data[code];

    return null;
  }

  /// Retrieves data from [props] at a given [path], falling back if needed.
  ///
  /// Returns a Map, List, or null if no data is found.
  Object? _l({String? path, bool fallback = true}) {
    path ??= _defaultPath;
    final data = props[path];
    if (data is! Map) return data;
    final ld = _f(data, fallback);
    if (ld is Map && ld.isNotEmpty) return ld;
    if (ld is List && ld.isNotEmpty) return ld;
    return null;
  }

  /// Separator for compound keys in nested maps.
  String separator = ":";

  /// Finds a nested value for a [key] in translations, optionally using a [name] prefix.
  ///
  /// Supports nested paths using the `separator`.
  Object? _find(
    String key, {
    String? name,
    String? path,
    bool fallback = true,
  }) {
    key = name == null || name.isEmpty ? key : "$name$separator$key";
    Object? data = _l(path: path, fallback: fallback);
    if (data is! Map) return null;
    if (data.containsKey(key)) return data[key];
    return data.read(key, separator: separator);
  }

  /// Converts numeric characters in a string to the locale-specific digits.
  ///
  /// If [applyRtl] is true, reverses digit order for RTL languages.
  String _ln(String value, {bool applyRtl = true}) {
    if (!RegExp(r'\d').hasMatch(value)) return value;

    String digits = kDigits[languageCode] ?? "0123456789";

    Map<String, String> mDigits = {
      '0': digits[0],
      '1': digits[1],
      '2': digits[2],
      '3': digits[3],
      '4': digits[4],
      '5': digits[5],
      '6': digits[6],
      '7': digits[7],
      '8': digits[8],
      '9': digits[9],
    };

    final words = RegExp(r'\d+|\D+').allMatches(value).map((m) {
      return m.group(0);
    }).whereType<String>();

    final output = words.map((e) {
      if (!RegExp(r'^\d+$').hasMatch(e)) return e;
      String digits = e.replaceAllMapped(RegExp(r'\d'), (m) {
        return mDigits[m.group(0)] ?? '';
      });
      if (applyRtl && digits.length > 1 && textDirection == TextDirection.rtl) {
        return digits.split('').reversed.join();
      }
      return digits;
    });

    return output.join();
  }

  /// Returns true if auto-translation mode is active.
  bool get isAutoTranslatedMode {
    if (!autoTranslateEnable || _translator == null) return false;
    if (languageCode == fallbackLocale.languageCode) return false;
    return true;
  }

  /// Recursively auto-translates a value (String, Map, or Iterable) if enabled.
  ///
  /// Only translates keys listed in [autoTranslatorFields] if [key] is provided.
  Object? _tr(
    Object? value,
    bool enabled, {
    List<String> autoTranslatorFields = const [],
    String? key,
  }) {
    if (value == null) return value;
    if (!isAutoTranslatedMode || !enabled) return value;
    if (value is String) {
      if (value.isEmpty) return value;
      if (key != null && !autoTranslatorFields.contains(key)) {
        return value;
      }
      return _translator!.tr(value);
    }
    if (value is Iterable) {
      if (value.isEmpty) return value;
      final x = value.map((e) {
        return _tr(e, enabled, autoTranslatorFields: autoTranslatorFields);
      });
      if (value is Set) return x.toSet();
      return value.toList();
    }
    if (value is Map) {
      if (value.isEmpty) return value;
      return value.map((k, v) {
        return MapEntry(
          k,
          _tr(
            v,
            enabled,
            autoTranslatorFields: autoTranslatorFields,
            key: k.toString(),
          ),
        );
      });
    }
    return value;
  }

  /// Finds a key and applies auto-translation recursively if needed.
  ///
  /// Supports default values, Map/Iterable results, and selective auto-translation.
  Object? _trx(
    String key, {
    String? name,
    Object? defaultValue,
    bool applyTranslator = true,
    List<String> autoTranslatorFields = const [],
  }) {
    Object? data = _find(key, name: name, fallback: !applyTranslator);
    if (data != null) return data;
    data = _find(key, name: name);
    data ??= defaultValue;
    if (!isAutoTranslatedMode) return data;
    if (data is String) {
      if (data.isEmpty) return data;
      return _tr(
        data,
        applyTranslator,
        autoTranslatorFields: autoTranslatorFields,
      );
    }
    if (data is Map) {
      if (data.isEmpty) return data;
      return data.map((k, v) {
        return MapEntry(
          k,
          _tr(
            v,
            applyTranslator,
            autoTranslatorFields: autoTranslatorFields,
            key: k,
          ),
        );
      });
    }
    if (data is Iterable) {
      if (data.isEmpty) return data;
      return data.map((e) {
        return _tr(
          e,
          applyTranslator,
          autoTranslatorFields: autoTranslatorFields,
        );
      });
    }
    return data;
  }

  /// Localizes a single key as string.
  ///
  /// Applies numeric formatting, RTL support, argument replacement, and auto-translation.
  String _lt(
    String key, {
    String? name,
    String? defaultValue,
    bool applyNumber = false,
    bool applyRtl = false,
    bool applyTranslator = true,
    String Function(String)? replace,
    Map<String, Object?>? args,
  }) {
    Object? value = _find(key, name: name, fallback: false);
    applyTranslator = applyTranslator && value == null;
    value ??= _find(key, name: name);
    value ??= defaultValue;
    if (value is! String) return key;
    if (args != null) value = value.replace(args);
    if (replace != null) value = replace(value);
    if (applyTranslator) {
      final x = _tr(value, true);
      if (x is String && x.isNotEmpty) value = x;
    }
    if (applyNumber) value = _ln(value, applyRtl: applyRtl);
    return value;
  }

  /// Localizes a key returning an iterable (list) of strings.
  ///
  /// Applies auto-translation to each element if enabled.
  Iterable? _lts(
    String key, {
    String? name,
    List? defaultValue,
    bool applyTranslator = true,
    List<String> autoTranslatorFields = const [],
  }) {
    Object? data = _trx(
      key,
      name: name,
      defaultValue: defaultValue,
      applyTranslator: applyTranslator,
      autoTranslatorFields: autoTranslatorFields,
    );
    if (data is! Iterable) return defaultValue ?? [];
    return data;
  }

  /// Shorthand static method for quick string translation.
  static String tr(String value) {
    final x = i._tr(value, true);
    return x is String && x.isNotEmpty ? x : value;
  }

  /// Returns localized string for numerical values, applying locale-specific digits.
  static String trNum(String value, {bool applyRtl = false}) {
    return i._ln(value, applyRtl: applyRtl);
  }

  /// Automatically translates a string asynchronously if translator is enabled.
  static Future<String?> translate(String input, [Locale? locale]) async {
    if (input.isEmpty) return null;
    if (_i?._translator != null) {
      return i._translator!.translate(input, locale ?? i.locale);
    }
    return null;
  }

  /// Localizes a single key into a string, applying optional formatting, arguments, and auto-translation.
  ///
  /// This method retrieves the translation for [key] from the internal translation maps.
  /// If no translation exists, [defaultValue] is used. You can pass arguments via [args]
  /// which will replace placeholders in the string (e.g., `{NUMBER}`) and handle conditional expressions.
  ///
  /// Numeric localization ([applyNumber]) and RTL adjustments ([applyRtl]) are applied automatically
  /// if enabled. You can also run a custom [replace] function on the final string.
  ///
  /// ### Examples
  /// ```dart
  /// final inp1 = "There {NUMBER > 1 ? \"are NUMBER items\" : \"is an item\"} in stock";
  /// Translation.localize("key", defaultValue: inp1, args: {'NUMBER': 1}); // "There is an item in stock"
  /// Translation.localize("key", defaultValue: inp1, args: {'NUMBER': 2}); // "There are 2 items in stock"
  ///
  /// final inp2 = "Status: {STATUS == active ? \"activated!\" : \"canceled!\"}";
  /// Translation.localize("key", defaultValue: inp2, args: {'STATUS': "active"});   // "Status: activated!"
  /// Translation.localize("key", defaultValue: inp2, args: {'STATUS': "inactive"}); // "Status: canceled!"
  ///
  /// final inp3 = "Status: {IS_ACTIVATED ? \"activated!\" : \"inactivated!\"}";
  /// Translation.localize("key", defaultValue: inp3, args: {'IS_ACTIVATED': true});  // "Status: activated!"
  /// Translation.localize("key", defaultValue: inp3, args: {'IS_ACTIVATED': false}); // "Status: inactivated!"
  ///
  /// final inp4 = "Last seen: {TIME: {a:now, b:3 min ago}}";
  /// Translation.localize("key", defaultValue: inp4, args: {"TIME": "a"}); // "Last seen: now"
  /// Translation.localize("key", defaultValue: inp4, args: {"TIME": "b"}); // "Last seen: 3 min ago"
  /// ```
  static String localize(
    String key, {
    String? name,
    String? defaultValue,
    bool applyNumber = false,
    bool applyRtl = false,
    bool applyTranslator = true,
    String Function(String)? replace,
    Map<String, Object?>? args,
  }) {
    return i._lt(
      key,
      name: name,
      defaultValue: defaultValue,
      applyNumber: applyNumber,
      applyTranslator: applyTranslator,
      applyRtl: applyRtl,
      replace: replace,
      args: args,
    );
  }

  /// Localizes a key into a list of strings.
  ///
  /// Retrieves an iterable translation for [key] and applies optional numeric formatting,
  /// RTL adjustments, auto-translation, argument replacement ([args]), and string replacement ([replace]).
  /// If no translation exists, [defaultValue] is used.
  ///
  /// ### Example
  /// ```dart
  /// final messages = [
  ///   "Hello, {NAME}!",
  ///   "Welcome to the app, {NAME}!"
  /// ];
  /// Translation.localizes("greetings", defaultValue: messages, args: {'NAME': "Alice"});
  /// // ["Hello, Alice!", "Welcome to the app, Alice!"]
  /// ```
  static List<String> localizes(
    String key, {
    String? name,
    List<String>? defaultValue,
    bool applyNumber = false,
    bool applyRtl = false,
    bool applyTranslator = true,
    String Function(String)? replace,
    Map<String, Object?>? args,
  }) {
    Iterable<String>? value = i
        ._lts(
          key,
          name: name,
          defaultValue: defaultValue,
          applyTranslator: applyTranslator,
        )
        ?.whereType<String>();
    if (value == null || value.isEmpty) value = defaultValue ?? [];
    if (args != null) value = value.map((e) => e.replace(args));
    if (replace != null) value = value.map(replace);
    if (applyNumber) value = value.map((e) => i._ln(e, applyRtl: applyRtl));
    return value.toList();
  }

  /// Retrieves a localized value of type [T] from the translation maps.
  ///
  /// This method looks up the translation for [key] (or [path] if key is not provided),
  /// applies auto-translation if enabled, and returns the value as type [T].
  /// You can optionally provide [name] to namespace the key, a [defaultValue] if the key
  /// does not exist, and a [parser] to convert the raw value into the desired type.
  ///
  /// ### Parameters
  /// - [key]: The translation key to lookup.
  /// - [path]: Optional path for the translation data. Used if [key] is null or not found.
  /// - [name]: Optional namespace for the key.
  /// - [defaultValue]: Value returned if no translation exists.
  /// - [applyTranslator]: Whether to apply auto-translation if enabled.
  /// - [autoTranslatorFields]: Keys that can be auto-translated.
  /// - [parser]: Optional function to parse the raw object into type [T].
  ///
  /// ### Returns
  /// - The translated value of type [T] if found, or [defaultValue] otherwise.
  ///
  /// ### Example
  /// ```dart
  /// final value = Translation.get<String>(
  ///   key: "welcome_message",
  ///   defaultValue: "Welcome!",
  /// );
  /// ```
  static T? get<T extends Object?>({
    String? key,
    String? path,
    String? name,
    T? defaultValue,
    bool applyTranslator = true,
    List<String> autoTranslatorFields = const [],
    T? Function(Object?)? parser,
  }) {
    Object? localed;
    if ((key ?? '').isNotEmpty) {
      localed = i._trx(
        key!,
        name: name,
        defaultValue: defaultValue,
        applyTranslator: applyTranslator,
        autoTranslatorFields: autoTranslatorFields,
      );
      applyTranslator = applyTranslator && localed == null;
      localed ??= i._l(path: path);
    } else {
      localed = i._l(path: path);
    }
    if (localed is! Map && localed is! Iterable && localed is T) return localed;
    if (localed == null) {
      if (defaultValue is T) return defaultValue;
      localed = defaultValue;
    }
    if (applyTranslator) {
      localed = i._tr(
        localed,
        true,
        autoTranslatorFields: autoTranslatorFields,
      );
    }
    if (localed is T) return localed;
    if (parser != null) return parser(localed);
    return null;
  }

  /// Retrieves a localized list of values of type [T] from the translation maps.
  ///
  /// Similar to [get], but returns a list of items. Handles auto-translation, default values,
  /// and optional parsing of individual elements.
  ///
  /// ### Parameters
  /// - [key]: Translation key to lookup.
  /// - [path]: Optional path for the translation data.
  /// - [name]: Optional namespace for the key.
  /// - [defaultValue]: List returned if no translation exists.
  /// - [applyTranslator]: Whether to apply auto-translation if enabled.
  /// - [autoTranslatorFields]: Keys that can be auto-translated.
  /// - [parser]: Optional function to parse each element into type [T].
  ///
  /// ### Returns
  /// - A list of translated values of type [T]. Returns [defaultValue] if no translation exists.
  ///
  /// ### Example
  /// ```dart
  /// final messages = Translation.gets<String>(
  ///   key: "welcome_messages",
  ///   defaultValue: ["Hello!", "Welcome!"],
  /// );
  /// ```
  static List<T> gets<T extends Object?>({
    String? key,
    String? path,
    String? name,
    List<T>? defaultValue,
    bool applyTranslator = true,
    List<String> autoTranslatorFields = const [],
    T? Function(Object?)? parser,
  }) {
    Object? localed;
    if ((key ?? '').isNotEmpty) {
      localed = i._trx(
        key!,
        name: name,
        defaultValue: defaultValue,
        applyTranslator: applyTranslator,
        autoTranslatorFields: autoTranslatorFields,
      );
      applyTranslator = applyTranslator && localed == null;
      localed ??= i._l(path: path);
    } else {
      localed = i._l(path: path);
    }
    if (localed is Iterable<T>) return localed.toList();
    if (localed == null) {
      if (defaultValue != null) return defaultValue;
      localed = defaultValue;
    }
    if (applyTranslator) {
      localed = i._tr(
        localed,
        true,
        autoTranslatorFields: autoTranslatorFields,
      );
    }
    if (localed is! Iterable) return defaultValue ?? [];
    final parsed = localed.map((e) {
      if (e is T) return e;
      if (parser != null) return parser(e);
      return null;
    });
    final filtered = parsed.whereType<T>().toList();
    return filtered;
  }

  @override
  void dispose() {
    _translator?.dispose();
    super.dispose();
  }
}
