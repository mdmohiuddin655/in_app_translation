import 'package:flutter/material.dart';

import '../src/delegate.dart';
import '../src/translation.dart';

/// A provider widget to initialize and manage translations throughout the app.
///
/// It wraps the entire widget tree and sets up:
/// - Default and supported locales
/// - Optional live translation updates
/// - Translation delegate for fetching or customizing translations
/// - Optional logging and connection settings
class TranslationProvider extends StatefulWidget {
  /// The default locale to use if none is specified.
  final Object? defaultLocale;

  /// A list of supported locales in the app.
  final Iterable supportedLocales;

  /// Whether to enable connection features (like fetching translations remotely).
  final bool connection;

  /// Whether to listen for translation changes.
  final bool listening;

  /// Whether to notify the provider when translations change.
  final bool notifiable;

  /// Show debug logs.
  final bool showLogs;

  /// Optional paths to translation files or sources.
  final Set<String>? paths;

  /// Delegate responsible for providing translations.
  final TranslationDelegate? delegate;

  /// The child widget tree that depends on translations.
  final Widget child;

  /// Callback when the provider is ready and initialized.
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
  /// Called when translation data changes.
  void changed() {
    if (!mounted) return;
    setState(() {});
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    // Initialize the Translation system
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

    // Add listeners if notifiable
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

  /// Updates the translation locale if system locales change.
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
