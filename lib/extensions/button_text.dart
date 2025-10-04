import 'dart:ui';

import '../enums/button_type.dart';
import '../utils/texture_icons.dart';

/// Extension on [Locale] to provide convenient text representation
/// for use in translation buttons or UI elements.
extension TranslationButtonTextExtension on Locale {
  /// Returns the default text representation of the locale.
  ///
  /// By default, uses [TranslationButtonType.flagAndNameInEn].
  String get text => textWithOptions();

  /// Returns a text representation of the [Locale] with custom options.
  ///
  /// Parameters:
  /// - [type]: Determines how the locale is displayed (flag, name, code, or combination). Defaults to `TranslationButtonType.flagAndNameInEn`.
  /// - [markAsDefault]: If `true` and the locale matches the app default, appends "(Default)" to the text.
  /// - [selectedIcon]: Optionally appends a custom icon if the locale is currently selected.
  ///
  /// Example usage:
  /// ```dart
  /// Locale locale = Locale('es', 'ES');
  /// String text1 = locale.text; // Uses default type (flag + English name)
  /// String text2 = locale.textWithOptions(
  ///   type: TranslationButtonType.flagAndName,
  ///   markAsDefault: true,
  ///   selectedIcon: TextureIcons.check,
  /// );
  /// print(text2); // Output: "🇪🇸  Español (Default) ✔"
  /// ```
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
