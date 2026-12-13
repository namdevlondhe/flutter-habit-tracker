import 'package:meta/meta.dart';

enum ThemePreference { system, light, dark }

/// The user's preferences.
@immutable
final class AppSettings {
  const new({
    this.theme = ThemePreference.system,
    this.dynamicColor = true,
    this.firstWeekday = DateTime.monday,
    this.weightKg,
    this.remindersOn = true,
  });

  final ThemePreference theme;

  /// Use the wallpaper colours on Android 12 and later.
  final bool dynamicColor;

  /// [DateTime.monday] or [DateTime.sunday], usually; weekly targets reset on it.
  final int firstWeekday;

  /// For calorie estimates; null hides them.
  final double? weightKg;

  /// Habit reminders are scheduled only while this is on.
  final bool remindersOn;

  AppSettings copyWith({
    ThemePreference? theme,
    bool? dynamicColor,
    int? firstWeekday,
    double? Function()? weightKg,
    bool? remindersOn,
  }) => AppSettings(
    theme: theme ?? this.theme,
    dynamicColor: dynamicColor ?? this.dynamicColor,
    firstWeekday: firstWeekday ?? this.firstWeekday,
    weightKg: weightKg != null ? weightKg() : this.weightKg,
    remindersOn: remindersOn ?? this.remindersOn,
  );

  @override
  bool operator ==(Object other) =>
      other is AppSettings &&
      other.theme == theme &&
      other.dynamicColor == dynamicColor &&
      other.firstWeekday == firstWeekday &&
      other.weightKg == weightKg &&
      other.remindersOn == remindersOn;

  @override
  int get hashCode => Object.hash(theme, dynamicColor, firstWeekday, weightKg, remindersOn);
}
