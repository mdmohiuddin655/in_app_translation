import 'package:flutter/material.dart';

import '../src/translation.dart';

/// A mixin to simplify locale, translation, and text direction handling in `StatefulWidget`s.
///
/// Provides convenient methods for accessing translations, numeric formatting,
/// and locale changes. Automatically listens to translation changes when used.
mixin TranslationMixin<S extends StatefulWidget> on State<S> {
  /// Name used for context-specific translation keys.
  String get name;

  /// Whether the mixin should automatically listen to translator changes.
  bool get translationAutoMode => true;

  /// Whether the mixin should automatically listen to general translation changes.
  bool get translationChangedMode => true;

  /// Current active locale.
  Locale get locale => Translation.i.locale;

  /// Current language code.
  String get languageCode => Translation.languageCode;

  /// Current text direction based on locale.
  TextDirection get textDirection => Translation.textDirection;

  /// List of supported locales.
  List<Locale> get supportedLocales => List.of(Translation.i.supportedLocales);

  /// Change the current locale.
  void changeLocale(Locale? value) => Translation.changeLocale(value);

  /// Open a locale selection dialog.
  void selectLocale(BuildContext context, [String? reason]) {
    Translation.selectLocale(context, reason);
  }

  /// Translate a string using the current locale.
  String tr(String value) => Translation.tr(value);

  /// Translate a string and apply numerical digit replacement if needed.
  String trNum(String value, {bool applyRtl = true}) {
    return Translation.trNum(value, applyRtl: applyRtl);
  }

  /// Alias for `tr`.
  String translate(String value) => Translation.tr(value);

  /// Localize a string using a key and optional arguments.
  String localize(
    String key, {
    String? defaultValue,
    String Function(String)? replace,
    bool applyNumber = false,
    bool applyTranslator = true,
    bool applyRtl = false,
    Map<String, Object?>? args,
  }) {
    return Translation.localize(
      key,
      name: name,
      defaultValue: defaultValue,
      replace: replace,
      applyNumber: applyNumber,
      applyRtl: applyRtl,
      applyTranslator: applyTranslator,
      args: args,
    );
  }

  /// Localize a list of strings.
  List<String> localizes(
    String key, {
    List<String>? defaultValue,
    String Function(String)? replace,
    bool applyNumber = false,
    bool applyRtl = false,
    bool applyTranslator = true,
    Map<String, Object?>? args,
  }) {
    return Translation.localizes(
      key,
      name: name,
      defaultValue: defaultValue,
      replace: replace,
      applyNumber: applyNumber,
      applyTranslator: applyTranslator,
      applyRtl: applyRtl,
      args: args,
    );
  }

  /// Get a localized object of type `E` from translation data.
  E? get<E extends Object?>({
    String? key,
    String? path,
    E? defaultValue,
    E? Function(Object?)? parser,
    bool applyTranslator = true,
    List<String> autoTranslatorFields = const [],
  }) {
    return Translation.get(
      key: key,
      path: path,
      name: name,
      defaultValue: defaultValue,
      parser: parser,
      applyTranslator: applyTranslator,
      autoTranslatorFields: autoTranslatorFields,
    );
  }

  /// Get a list of localized objects of type `E` from translation data.
  List<E> gets<E extends Object?>({
    String? key,
    String? path,
    List<E>? defaultValue,
    bool applyTranslator = true,
    E? Function(Object?)? parser,
    List<String> autoTranslatorFields = const [],
  }) {
    return Translation.gets(
      key: key,
      path: path,
      name: name,
      defaultValue: defaultValue,
      applyTranslator: applyTranslator,
      autoTranslatorFields: autoTranslatorFields,
      parser: parser,
    );
  }

  /// Trigger a rebuild when translation changes.
  void translationChanged() {
    if (!mounted) return;
    setState(() {});
  }

  @override
  void initState() {
    super.initState();
    if (translationAutoMode) {
      Translation.i.translator?.addListener(translationChanged);
    }
    if (translationChangedMode) {
      Translation.i.addListener(translationChanged);
    }
  }

  @override
  void dispose() {
    if (translationAutoMode) {
      Translation.i.translator?.removeListener(translationChanged);
    }
    if (translationChangedMode) {
      Translation.i.removeListener(translationChanged);
    }
    super.dispose();
  }
}
