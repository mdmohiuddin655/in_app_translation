import 'package:flutter/material.dart';
import 'package:in_app_remote/remote.dart';

abstract class TranslationDelegate extends RemoteDelegate {
  const TranslationDelegate();

  Future<Object?> get defaultLocale;

  Future<void> changed(Locale locale);

  Future<Locale?> select(BuildContext context, String? reason);
}
