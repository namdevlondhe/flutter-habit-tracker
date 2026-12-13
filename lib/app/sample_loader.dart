import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habits/app/providers.dart';
import 'package:habits/domain/sample_data.dart';

/// Replaces every habit and workout with the sample history, ending today.
/// Some sample habits have reminders, so this asks to show notifications.
Future<void> loadSampleData(WidgetRef ref) async {
  final sample = SampleData.generate(ref.read(todayProvider));
  final reminders = ref.read(remindersProvider);
  await ref
      .read(storeProvider)
      .replaceAll(habits: sample.habits, checkIns: sample.checkIns, workouts: sample.workouts);
  if (reminders.supported && ref.read(currentSettingsProvider).remindersOn) {
    await reminders.requestPermission();
    ref.invalidate(notificationsAllowedProvider);
  }
}
