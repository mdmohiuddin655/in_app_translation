import 'package:flutter/material.dart';

import '../enums/button_type.dart';
import '../src/translation.dart';
import 'mixin.dart';

/// A button widget that allows users to select or change the current locale.
///
/// Supports different styles, optional custom builders, and callback when the locale changes.
class TranslationButton extends StatefulWidget {
  /// Reason or context for the button, e.g., "bottom_sheet".
  final String reason;

  final String? name;

  /// Whether to ignore pointer events (disable interaction).
  final bool ignorePointer;

  /// Padding around the button content.
  final EdgeInsets? padding;

  /// Optional decoration for the button container.
  final BoxDecoration? decoration;

  /// Type of the button determining what is displayed (flag, code, or both).
  final TranslationButtonType type;

  /// Whether this button should be marked as the default language.
  final bool markAsDefault;

  /// Text style for the button label.
  final TextStyle? textStyle;

  /// Optional builder to fully customize the button UI.
  final Widget Function(BuildContext context, String text)? builder;

  /// Callback invoked when the locale changes.
  final ValueChanged<Locale>? onChanged;

  const TranslationButton({
    super.key,
    this.reason = "bottom_sheet",
    this.name,
    this.ignorePointer = false,
    this.decoration,
    this.padding,
    this.type = TranslationButtonType.flagAndCode,
    this.markAsDefault = false,
    this.textStyle,
    this.builder,
    this.onChanged,
  });

  @override
  State<TranslationButton> createState() => _TranslationButtonState();
}

class _TranslationButtonState extends State<TranslationButton>
    with TranslationMixin {
  @override
  void translationChanged() {
    super.translationChanged();
    if (widget.onChanged != null) widget.onChanged!(locale);
  }

  @override
  Widget build(BuildContext context) {
    final text = widget.type.text(locale, markAsDefault: widget.markAsDefault);
    Widget child = Container(
      decoration: widget.decoration ?? BoxDecoration(color: Colors.transparent),
      padding: widget.padding,
      child: Text(text, textDirection: textDirection, style: widget.textStyle),
    );
    if (widget.builder != null) {
      child = widget.builder!(context, text);
    }
    if (!widget.ignorePointer) {
      return GestureDetector(
        onTap: () => Translation.selectLocale(context),
        child: child,
      );
    }
    return child;
  }

  @override
  String get name => widget.name ?? "translation:button";
}
