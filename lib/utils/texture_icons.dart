/// A collection of commonly used **text-based icons**.
///
/// Provides easy access to Unicode symbols for UI elements like check marks,
/// crosses, and circles.
class TextureIcons {
  /// No icon / empty icon.
  static const none = TextureIcons('');

  /// Check mark symbol ✔
  static const checkMark = TextureIcons("✔");

  /// Grey check mark ✔️
  static const checkMarkGrey = TextureIcons("✔️");

  /// Green check mark inside a box ✅
  static const checkMarkBoxGreen = TextureIcons("✅");

  /// Grey check mark inside a box ☑️
  static const checkMarkBoxGrey = TextureIcons("☑️");

  /// Red cross mark ❌
  static const crossMarkRed = TextureIcons("❌");

  /// Cross mark ✖
  static const crossMark = TextureIcons("✖");

  /// Grey cross mark ✖️
  static const crossMarkGrey = TextureIcons("✖️");

  /// Blocked cross mark 🚫
  static const crossMarkBlocked = TextureIcons("🚫");

  /// Radio button circle 🔘
  static const circleRadio = TextureIcons("🔘");

  /// White circle ⚪
  static const circleWhite = TextureIcons("⚪");

  /// Black circle ⚫
  static const circleBlack = TextureIcons("⚫");

  /// Red circle 🔴
  static const circleRed = TextureIcons("🔴");

  /// Green circle 🟢
  static const circleGreen = TextureIcons("🟢");

  /// The actual Unicode symbol for the icon.
  final String icon;

  /// Returns true if the icon is empty (i.e., `none`).
  bool get isNone => icon.isEmpty;

  /// Creates a custom texture icon.
  const TextureIcons(this.icon);

  @override
  String toString() => icon;
}
