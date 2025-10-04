import 'package:flutter/material.dart';

import '../enums/button_type.dart';
import '../src/translation.dart';
import 'mixin.dart';

class TranslationButton extends StatefulWidget {
  final String reason;
  final bool ignorePointer;
  final EdgeInsets? padding;
  final BoxDecoration? decoration;
  final TranslationButtonType type;
  final bool markAsDefault;
  final TextStyle? textStyle;
  final Widget Function(BuildContext context, String text)? builder;
  final ValueChanged<Locale>? onChanged;

  const TranslationButton({
    super.key,
    this.reason = "bottom_sheet",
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
  String get name => "translation:button";
}
