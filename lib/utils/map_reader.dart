/// A utility class to safely read nested values from a `Map` using a separator.
///
/// Example:
/// ```dart
/// final data = {
///   "user": {
///     "profile": {
///       "name": "John Doe"
///     }
///   }
/// };
///
/// final name = MapReader.read<String>("user/profile/name", data);
/// print(name); // John Doe
/// ```
class MapReader {
  const MapReader._();

  /// Internal recursive method to read a nested value from a map.
  static Object? _read(String key, Map map, String separator, [Object? root]) {
    List<String> keys = key.split(separator);
    if (keys.length > 1) {
      final firstKey = keys.first;
      if (map.containsKey(firstKey) && map[firstKey] is! String) {
        final current = map[keys.last] ?? map[key];
        return _read(
          key.substring(key.indexOf(separator) + 1),
          map[firstKey],
          separator,
          current is String ? current : root,
        );
      }
    }

    return map[key] ?? root;
  }

  /// Safely reads a value of type [T] from a nested [Map] using [key] and [separator].
  ///
  /// Returns `null` if the key does not exist or if the value is not of type [T].
  static T? read<T extends Object?>(
    String key,
    Map data, {
    String separator = "/",
  }) {
    if (key.isEmpty || data.isEmpty || separator.isEmpty) return null;

    final x = _read(key, data, separator);
    if (x is T) return x;
    return null;
  }
}

/// Extension helper to read nested values directly on `Map` instances.
///
/// Example:
/// ```dart
/// final data = {
///   "settings": {
///     "theme": "dark",
///   }
/// };
///
/// final theme = data.read<String>("settings/theme");
/// print(theme); // dark
/// ```
extension MapReaderHelper on Map {
  T? read<T extends Object?>(String key, {String separator = "/"}) {
    return MapReader.read(
      key,
      this,
      separator: separator,
    );
  }
}
