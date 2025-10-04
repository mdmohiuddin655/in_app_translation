import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_translation/in_app_translation.dart';
import 'package:in_app_translator/in_app_translator.dart';

// -----------------------------------------------------------------------------
// MOCK TRANSLATION DELEGATES
// -----------------------------------------------------------------------------

class MockTranslationDelegate extends TranslationDelegate {
  final Map<String, Map<String, dynamic>> _mockStorage = {
    'translations': {
      'en': {'hello': 'Welcome'},
      'es': {'hello': 'Bienvenido'},
    }
  };

  Locale _currentLocale = const Locale('en', 'US');

  @override
  Future<Object?> get defaultLocale async => _currentLocale;

  @override
  Future<String> asset(String name, String path) async {
    return '';
  }

  @override
  Future<void> loaded() async {}

  @override
  Future<void> changes(String name, String path) async {}

  @override
  Future<void> loading() async {}

  @override
  Future<void> ready(String name, String path) async {}

  @override
  Future<void> changed(Locale locale) async {
    _currentLocale = locale;
    debugPrint(
        '[MockTranslationDelegate] Locale changed to: ${locale.languageCode}');
  }

  @override
  Future<Map?> cache(String name, String path) async {
    // Simulate returning locally cached data
    debugPrint('[MockTranslationDelegate] cache($name, $path)');
    return _mockStorage[name];
  }

  @override
  Future<Map?> fetch(String name, String path) async {
    // Simulate fetching remote data (with a small delay)
    debugPrint('[MockTranslationDelegate] fetch($name, $path)');
    await Future.delayed(const Duration(milliseconds: 50));
    return _mockStorage[name];
  }

  @override
  Future<bool> save(String name, String path, Map? data) async {
    // Save updated data into memory
    debugPrint('[MockTranslationDelegate] save($name, $path)');
    if (data != null) {
      _mockStorage[name] = Map<String, dynamic>.from(data);
      return true;
    }
    return false;
  }

  @override
  Future<Locale?> select(BuildContext context, String? reason) async {
    // Simulate user selecting a new locale
    return const Locale('es', 'ES');
  }

  @override
  Stream<Map<String, dynamic>> listen(String name, String path) async* {
    // Simulate continuous remote updates
    await Future<void>.delayed(const Duration(milliseconds: 50));
    yield _mockStorage['translations']!;
  }
}

class MockTranslatorDelegate extends TranslatorDelegate {
  @override
  Future<String> translate(String source, Locale locale) async {
    if (locale.languageCode == 'es') {
      if (source.toLowerCase() == 'welcome') return 'Bienvenido';
    }
    return source;
  }
}

// -----------------------------------------------------------------------------
// TESTS
// -----------------------------------------------------------------------------

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await Translation.init(
      delegate: MockTranslationDelegate(),
      translator: MockTranslatorDelegate(),
      connected: true,
      listening: true,
      showLogs: false,
      autoTranslateMode: true,
      defaultLocale: const Locale('en', 'US'),
      supportedLocales: const [
        Locale('en', 'US'),
        Locale('es', 'ES'),
      ],
    );
  });

  test('should load English translation', () async {
    await Future.delayed(const Duration(milliseconds: 100));
    final result = Translation.localize('hello');
    expect(result, equals('Welcome'));
  });

  test('should change locale and return Spanish translation', () async {
    Translation.changeLocale(const Locale('es', 'ES'));
    await Future.delayed(const Duration(milliseconds: 100));
    final result = Translation.localize('hello');
    expect(result, equals('Bienvenido'));
  });

  testWidgets('TranslationButton updates text on change', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: TranslationProvider(
          delegate: MockTranslationDelegate(),
          supportedLocales: const [Locale('en', 'US'), Locale('es', 'ES')],
          notifiable: true, // <-- ensures Translation.i notifies rebuilds
          child: Builder(
            builder: (context) {
              return Scaffold(
                body: Center(
                  child: AnimatedBuilder(
                    animation: Translation.i, // <-- listens to locale changes
                    builder: (context, _) {
                      return Text(Translation.localize('hello'));
                    },
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Initial locale: English
    expect(find.text('Welcome'), findsOneWidget);

    // Change locale to Spanish
    Translation.changeLocale(const Locale('es', 'ES'));
    await tester.pumpAndSettle();

    // Text should now update
    expect(find.text('Bienvenido'), findsOneWidget);
  });
}
