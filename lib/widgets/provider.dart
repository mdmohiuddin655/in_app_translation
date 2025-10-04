import 'package:flutter/material.dart';

import '../src/delegate.dart';
import '../src/translation.dart';

class TranslationProvider extends StatefulWidget {
  final Object? defaultLocale;
  final Iterable supportedLocales;
  final bool connection;
  final bool listening;
  final bool notifiable;
  final bool showLogs;
  final Set<String>? paths;
  final TranslationDelegate? delegate;
  final Widget child;
  final VoidCallback? onReady;

  const TranslationProvider({
    super.key,
    this.delegate,
    this.defaultLocale,
    this.connection = false,
    this.listening = false,
    this.notifiable = false,
    this.showLogs = false,
    this.supportedLocales = const [],
    this.paths,
    this.onReady,
    required this.child,
  });

  @override
  State<TranslationProvider> createState() => _TranslationProviderState();
}

class _TranslationProviderState extends State<TranslationProvider>
    with WidgetsBindingObserver {
  void changed() {
    if (!mounted) return;
    setState(() {});
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    Translation.init(
      connected: widget.connection,
      showLogs: widget.showLogs,
      listening: widget.listening,
      paths: widget.paths,
      delegate: widget.delegate,
      defaultLocale: widget.defaultLocale ??
          WidgetsBinding.instance.platformDispatcher.locales.firstOrNull,
      supportedLocales: widget.supportedLocales,
      onReady: widget.onReady,
    );
    if (widget.notifiable) {
      Translation.i.addListener(changed);
      Translation.i.translator?.addListener(changed);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    if (widget.notifiable) {
      Translation.i.removeListener(changed);
      Translation.i.translator?.removeListener(changed);
    }
    Translation.i.dispose();
    super.dispose();
  }

  @override
  void didChangeLocales(List<Locale>? locales) {
    super.didChangeLocales(locales);
    final currentLocale = locales?.firstOrNull;
    Translation.changeLocale(currentLocale);
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
