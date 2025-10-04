import 'package:flutter/material.dart';

import '../src/translation.dart';

mixin TranslationMixin<S extends StatefulWidget> on State<S> {
  String get name;

  bool get translationAutoMode => true;

  bool get translationChangedMode => true;

  Locale get locale => Translation.i.locale;

  String get languageCode => Translation.languageCode;

  TextDirection get textDirection => Translation.textDirection;

  List<Locale> get supportedLocales => List.of(Translation.i.supportedLocales);

  void changeLocale(Locale? value) => Translation.changeLocale(value);

  void selectLocale(BuildContext context, [String? reason]) {
    Translation.selectLocale(context, reason);
  }

  String tr(String value) => Translation.tr(value);

  String trNum(String value, {bool applyRtl = true}) {
    return Translation.trNum(value, applyRtl: applyRtl);
  }

  String translate(String value) => Translation.tr(value);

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
