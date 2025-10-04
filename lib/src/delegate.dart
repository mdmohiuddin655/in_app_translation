import 'package:flutter/material.dart';
import 'package:in_app_remote/remote.dart';

/// A delegate interface for managing translations and locale changes.
///
/// Extend this class to provide your own implementation for handling
/// translation data, default locale, and user locale selection.
abstract class TranslationDelegate extends RemoteDelegate {
  /// Creates a [TranslationDelegate].
  const TranslationDelegate();

  /// Returns the default locale for the application.
  ///
  /// This is typically loaded from user preferences, device settings,
  /// or a default configuration.
  ///
  /// Example:
  /// ```dart
  /// @override
  /// Future<Object?> get defaultLocale async => Locale('en', 'US');
  /// ```
  Future<Object?> get defaultLocale;

  /// Called whenever the application locale changes.
  ///
  /// Implement this to handle saving the new locale or updating dependent services.
  ///
  /// Example:
  /// ```dart
  /// @override
  /// Future<void> changed(Locale locale) async {
  ///   await saveLocaleToPreferences(locale);
  /// }
  /// ```
  Future<void> changed(Locale locale);

  /// Allows the user to select a locale.
  ///
  /// The [reason] parameter can describe why the selection is triggered,
  /// e.g., "settings_screen" or "first_launch".
  ///
  /// Returns the selected [Locale] or `null` if no selection is made.
  ///
  /// Example:
  /// ```dart
  /// @override
  /// Future<Locale?> select(BuildContext context, String? reason) async {
  ///   return await showLocalePickerDialog(context);
  /// }
  /// ```
  Future<Locale?> select(BuildContext context, String? reason);
}
