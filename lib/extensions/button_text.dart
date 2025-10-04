import 'dart:ui';

import '../enums/button_type.dart';
import '../utils/texture_icons.dart';

extension TranslationButtonTextExtension on Locale {
  String get text => textWithOptions();

  String textWithOptions({
    TranslationButtonType type = TranslationButtonType.flagAndNameInEn,
    bool markAsDefault = false,
    TextureIcons selectedIcon = TextureIcons.none,
  }) {
    return type.text(
      this,
      markAsDefault: markAsDefault,
      selectedIcon: selectedIcon,
    );
  }
}
