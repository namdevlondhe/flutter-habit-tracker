import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habits/app/app.dart';
import 'package:habits/app/providers.dart';
import 'package:habits/platform/host_bridge.dart';
import 'package:habits/platform/reminders.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final android = !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  runApp(
    ProviderScope(
      overrides: [
        if (android) hostBridgeProvider.overrideWithValue(AndroidHostBridge()),
        if (android) remindersProvider.overrideWithValue(AndroidReminders()),
      ],
      child: const HabitsApp(),
    ),
  );
}
