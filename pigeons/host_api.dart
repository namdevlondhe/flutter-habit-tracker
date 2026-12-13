// The contract between the Flutter app and its Android host. Regenerate the
// Dart and Kotlin code after changing it:
//
//   dart run pigeon --input pigeons/host_api.dart
//
// Pigeon reads classic constructors, so this file keeps them.
// ignore_for_file: unnecessary_type_name_in_constructor
import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(
  PigeonOptions(
    dartOut: 'lib/platform/host_api.g.dart',
    kotlinOut: 'android/app/src/main/kotlin/dev/namdev/habits/bridge/HostApi.g.kt',
    kotlinOptions: KotlinOptions(package: 'dev.namdev.habits.bridge'),
    dartPackageName: 'habits',
  ),
)
/// How a habit row in the widget reacts to a tap.
enum WidgetTap {
  /// Done / not done.
  toggle,

  /// Adds one, up to the target.
  increment,

  /// Opens the app (minutes are logged there).
  open,
}

class WidgetHabit {
  WidgetHabit({
    required this.id,
    required this.emoji,
    required this.name,
    required this.color,
    required this.amount,
    required this.target,
    required this.tap,
    required this.progressText,
  });

  int id;
  String emoji;
  String name;

  /// ARGB.
  int color;
  int amount;
  int target;
  WidgetTap tap;

  /// Shown under the name, such as "3 / 8 glasses" or "🔥 12 days".
  String progressText;
}

/// Today's habits, as the home-screen widget shows them.
class WidgetSnapshot {
  WidgetSnapshot({
    required this.epochDay,
    required this.title,
    required this.emptyText,
    required this.staleText,
    required this.habits,
  });

  /// The day the snapshot is for, in days since 1970-01-01. On a later day
  /// the widget shows [staleText] until the app sends a new snapshot.
  int epochDay;
  String title;
  String emptyText;
  String staleText;
  List<WidgetHabit> habits;
}

/// A tap on the widget that the app hasn't saved yet.
class PendingCheckIn {
  PendingCheckIn({required this.habitId, required this.epochDay, required this.delta});

  int habitId;
  int epochDay;
  int delta;
}

@HostApi()
abstract class HabitsHostApi {
  /// Saves the snapshot and redraws every placed widget.
  void updateWidget(WidgetSnapshot snapshot);

  /// Returns the queued widget taps and clears the queue.
  List<PendingCheckIn> takePendingCheckIns();

  /// Keeps the screen on, for the workout timer.
  void setKeepScreenOn(bool on);
}

@FlutterApi()
abstract class HabitsFlutterApi {
  /// The widget queued taps while the app was running.
  void pendingCheckInsAdded();
}
