import 'dart:ui';

import '../src/translation.dart';

extension TranslationStringHelper on String {
  String get tr => Translation.tr(this);

  Future<String> trAsync([Locale? locale]) {
    return Translation.translate(this, locale).then((value) => value ?? this);
  }

  String get trNumber => trWithOption(applyNumber: true, applyRtl: true);

  String get lt => trWithOption();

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

extension TranslationNumberHelper on num {
  String get trNumber => trNumWithOption();

  String trNumWithOption({bool applyRtl = true}) {
    return Translation.trNum(toString(), applyRtl: applyRtl);
  }
}
