import 'package:material_ui/material_ui.dart';

/// The brand colour when wallpaper colours are off or unavailable.
const seedColor = Color(0xFF2E7D32);

/// A full Material 3 scheme. Wallpaper colours from Android 12+ are used as
/// a seed rather than as-is, so every surface role is filled in.
ColorScheme appColorScheme(Brightness brightness, {ColorScheme? wallpaper}) =>
    ColorScheme.fromSeed(seedColor: wallpaper?.primary ?? seedColor, brightness: brightness);

ThemeData appTheme(ColorScheme scheme) => ThemeData(
  colorScheme: scheme,
  cardTheme: CardThemeData(
    elevation: 0,
    margin: EdgeInsets.zero,
    color: scheme.surfaceContainerLow,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    clipBehavior: Clip.antiAlias,
  ),
  snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  inputDecorationTheme: const InputDecorationTheme(border: OutlineInputBorder()),
  listTileTheme: const ListTileThemeData(contentPadding: EdgeInsets.symmetric(horizontal: 20)),
);

/// The colours of one habit, matched to the light or dark theme.
@immutable
final class HabitColors {
  const new({required this.accent, required this.container, required this.onContainer});

  factory of(BuildContext context, int argb) {
    final brightness = Theme.of(context).brightness;
    return _cache.putIfAbsent((argb, brightness), () {
      final scheme = ColorScheme.fromSeed(seedColor: Color(argb), brightness: brightness);
      return HabitColors(
        accent: scheme.primary,
        container: scheme.primaryContainer,
        onContainer: scheme.onPrimaryContainer,
      );
    });
  }

  static final _cache = <(int, Brightness), HabitColors>{};

  /// Rings, bars and the check button.
  final Color accent;

  /// The emoji's circle and done-day cells.
  final Color container;
  final Color onContainer;
}

/// Colours offered for new habits.
const habitPalette = [
  0xFF1E88E5,
  0xFF8E24AA,
  0xFFF4511E,
  0xFF43A047,
  0xFF6D4C41,
  0xFF3949AB,
  0xFFE53935,
  0xFF00897B,
  0xFFF9A825,
  0xFFD81B60,
];

/// Icons offered for new habits.
const habitEmoji = [
  '💧', '🧘', '📚', '🏃', '✍️', '🛌', '🥗', '🍎', '💪', '🚶', //
  '🚴', '🏊', '🧠', '🎸', '🎨', '🌱', '☀️', '🌙', '💊', '🦷', //
  '🧹', '📵', '🙏', '📝', '🎧', '🗣️', '☕', '🥦', '🐕', '💰', //
  '📞', '❤️', '⭐', '🎯', '🧴', '🍳', '🚰', '🧩', '🪴', '🎹', //
];
