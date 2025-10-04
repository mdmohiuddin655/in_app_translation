/// A class to store and manage a set of localized strings for different languages.
///
/// Example:
/// ```dart
/// final greetings = LocalizableString({
///   "en": "Hello",
///   "es": "Hola",
///   "fr": "Bonjour",
/// });
///
/// print(greetings.localize("es")); // "Hola"
/// print(greetings.localize("de")); // "Hello" (fallback to "en")
/// ```
class LocalizableString {
  final Map<String, String> _strings;

  /// Returns true if no localized strings are available.
  bool get isEmpty => _strings.isEmpty;

  /// Returns true if at least one localized string is available.
  bool get isNotEmpty => _strings.isNotEmpty;

  /// Creates a [LocalizableString] from a map of language codes to strings.
  const LocalizableString(this._strings);

  /// Creates an empty [LocalizableString].
  const LocalizableString.empty() : this(const {});

  /// Factory constructor that converts any object into a [LocalizableString].
  ///
  /// Ignores entries with empty keys or values.
  factory LocalizableString.from(Object? source) {
    if (source is! Map) return LocalizableString.empty();
    final entries = source.entries.map((e) {
      final key = e.key.toString();
      final value = e.value.toString();
      if (key.isEmpty || value.isEmpty) return null;
      return MapEntry(key, value);
    }).whereType<MapEntry<String, String>>();
    return LocalizableString(Map.fromEntries(entries));
  }

  /// Returns a copy of this object, optionally replacing the internal map.
  LocalizableString copyWith({Map<String, String>? strings}) {
    return LocalizableString(strings ?? _strings);
  }

  /// Adds or updates multiple localized strings in place and returns this instance.
  LocalizableString modifyWith({Map<String, String> strings = const {}}) {
    if (strings.isEmpty) return this;
    _strings.addAll(strings);
    return this;
  }

  /// Returns the localized string for the given [language] code.
  ///
  /// Falls back to English ("en") if the requested language is not found.
  String? localize(String language) => _strings[language] ?? _strings["en"];

  @override
  int get hashCode => _strings.hashCode;

  @override
  bool operator ==(Object other) {
    return other is LocalizableString && other._strings == _strings;
  }

  @override
  String toString() => "$_strings";
}

/// Extension helpers for nullable [LocalizableString] objects.
extension LocalizableStringHelper on LocalizableString? {
  /// Returns the [LocalizableString] itself or an empty instance if null.
  LocalizableString get use => this ?? LocalizableString.empty();

  /// Returns this instance if it contains at least one string; otherwise null.
  LocalizableString? get verified => use.isNotEmpty ? this : null;

  /// Returns the localized string for the given [language].
  String? localize(String language) => use.localize(language);
}
