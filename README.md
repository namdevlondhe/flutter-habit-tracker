# Habits: a Flutter habit and workout tracker

[![CI](https://github.com/namdevlondhe/flutter-habit-tracker/actions/workflows/ci.yml/badge.svg)](https://github.com/namdevlondhe/flutter-habit-tracker/actions/workflows/ci.yml)
[![Live demo](https://img.shields.io/badge/live_demo-web-2E7D32?logo=googlechrome&logoColor=white)](https://namdevlondhe.github.io/flutter-habit-tracker/)
![Flutter 3.50](https://img.shields.io/badge/Flutter-3.50-02569B?logo=flutter)
![Dart 3.14](https://img.shields.io/badge/Dart-3.14-0175C2?logo=dart)
![Platforms](https://img.shields.io/badge/platforms-Android%20%7C%20web-informational)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

A consumer-style Flutter app for keeping habits and logging workouts. It has
streaks that forgive rest days, a 26-week heatmap, an interval timer, reminders
that know when you've already done the habit, and an Android **home-screen
widget** that ticks habits off without opening the app, even while the app
isn't running.

**[Try it in the browser →](https://namdevlondhe.github.io/flutter-habit-tracker/)**
Tap *Try with sample data* to explore ten weeks of history. The web build keeps
your data in the browser. Reminders and the widget are Android features.

<p align="center"><img src="docs/demo.gif" width="300" alt="Ticking off habits, a habit's history, insights, the interval timer, and finishing the day from the home-screen widget"></p>

| Today | A habit | Insights | Interval timer | Home-screen widget | Dark, in Hindi |
|---|---|---|---|---|---|
| ![](docs/screenshots/1-today.png) | ![](docs/screenshots/2-habit.png) | ![](docs/screenshots/3-insights.png) | ![](docs/screenshots/4-timer.png) | ![](docs/screenshots/5-widget.png) | ![](docs/screenshots/6-dark-hindi.png) |

## What it shows

- **Flutter ↔ Android with Pigeon.** A typed contract in [`pigeons/host_api.dart`](pigeons/host_api.dart)
  generates the Dart and Kotlin code. Flutter sends the widget a snapshot of
  today. Kotlin hands back the taps made on the widget and keeps the screen on
  during workouts.
- **A Jetpack Glance widget that works offline from the app.** A tap updates
  the widget at once and goes into a queue. A running app saves it straight
  away through a `@FlutterApi` callback; otherwise the app saves the queue the
  next time it starts or resumes, dated to the day of the tap.
- **Reminders that think first.** The planning is pure Dart: skip today if the
  habit is done, rested or the time has passed, and hold weekly habits once
  their target is met. A notification's **Done** button saves the check-in from
  a background isolate, without opening the app. Reminders use exact alarms when
  Android allows them; otherwise they are inexact and Settings offers to allow them.
- **Domain logic with no Flutter in it.** Streaks (rest days don't break them;
  weekly habits count in weeks), schedules, insights, the interval timer and
  reminder plans live in [`lib/domain`](lib/domain). A test fails if any of it
  imports Flutter.
- **Offline-first storage with tested migrations.** Drift on SQLite, with
  schema snapshots in [`drift_schemas`](drift_schemas) and a v1 → v2 migration
  test that checks the data, not only the schema. The web build runs the same
  database as SQLite compiled to WebAssembly, in a web worker.
- **Animation and polish.** Animated progress rings, a check button that pops,
  confetti when the day is done (off when the system asks for reduced motion),
  a heatmap and week bars drawn with `CustomPainter`, wallpaper colours on
  Android 12+, light and dark themes.
- **Accessibility.** Check buttons, calendar days and heatmap cells have
  semantic labels. A widget test checks that a screen reader can tick a habit,
  not only open it.
- **Two languages.** English and Hindi, with ICU plurals and dates formatted by
  `intl`. Notification and widget texts follow the app's language.
- **Responsive layout.** A navigation bar on phones; a navigation rail and a
  readable 720 dp column on tablets and the web.

## Architecture

```mermaid
flowchart LR
  subgraph app["Flutter (lib/)"]
    UI["features/<br/>Today · Habit · Insights · Workouts · Settings"]
    P["app/providers.dart<br/>Riverpod 3"]
    DOM["domain/<br/>streaks · schedules · insights<br/>interval timer · reminder plans"]
    DB["data/HabitStore<br/>Drift (SQLite / WASM)"]
    FX["app/AppEffects<br/>sync on change and resume"]
    UI --> P --> DOM
    P --> DB
    FX --> P
  end
  subgraph android["Android (Kotlin)"]
    HB["bridge/HostBridge"]
    WS["widget/WidgetStore<br/>SharedPreferences + StateFlow"]
    GW["widget/HabitsWidget<br/>Jetpack Glance"]
    HB --> WS --> GW
    GW -- "tap: optimistic update + queue" --> WS
  end
  FX <-- "Pigeon: updateWidget, takePendingCheckIns,<br/>setKeepScreenOn / pendingCheckInsAdded" --> HB
  FX --> N["flutter_local_notifications<br/>exact or inexact alarms"]
  N -- "Done, from a background isolate" --> DB
```

| Folder | What's in it |
|---|---|
| `lib/domain` | Pure Dart: `Day`, `Habit` and `Schedule`, `HabitLog` (streaks, week progress), insights, `IntervalSession`, reminder planning, sample data |
| `lib/data` | Drift tables, converters, `HabitStore` and the generated migration steps |
| `lib/app` | Providers, router (`StatefulShellRoute`), theme, `AppEffects` (widget and reminder sync), texts |
| `lib/features` | Screens: today, habit (detail, edit, month calendar), insights (heatmap), workouts (timer, log), settings |
| `lib/platform` | `HostBridge` (Pigeon) and `Reminders` (notifications), each with a no-op version for the web and tests |
| `android/app/src/main/kotlin` | `MainActivity`, the Pigeon host, the Glance widget and its store |

## Run it

You need Flutter **3.50.3** (Dart 3.14). The code uses Dart 3.14's constructor
syntax (`new(...)`, `factory(...)`) and the `material_ui` package that replaced
`package:flutter/material.dart`.

```bash
flutter pub get
flutter run -d chrome          # the web build
flutter run -d <android-id>    # an Android 7+ phone or emulator
```

To try the widget, long-press the home screen, pick **Widgets**, find **Habits**
and add *Today's habits*. A release APK is attached to every CI run
(`habits-apk`). It is about 66 MB because it holds all three ABIs; Play's
per-ABI delivery (or `flutter build apk --split-per-abi`) brings it to about 24 MB.

## Tests

```bash
flutter test                                        # 87 unit and widget tests
(cd android && ./gradlew :app:testDebugUnitTest)    # 7 Kotlin tests for the widget's state and store
flutter test integration_test -d <android-id>      # the real Pigeon host and notification plugin
```

- **Domain:** days and weeks, schedules, daily and weekly streaks with rest days,
  insights, the interval timer, reminder planning and the sample data.
- **Data:** the store against in-memory SQLite, plus the schema and data
  migration tests.
- **Widgets:** the whole app on an in-memory database with a pinned clock: first
  start, checking off and undo, counting, widget taps arriving from the host,
  reminder "Done", creating and archiving a habit, a full Tabata session on a
  fake monotonic clock, tabs and Back, the navigation rail, the dark theme,
  blocked notifications and Hindi.
- **Kotlin:** optimistic taps, the tap queue, stale days and unreadable saved data.

CI regenerates all generated code (Drift, localizations, Pigeon) and fails on any
difference. It then checks formatting, analyzes with `very_good_analysis`, runs
every test, builds the release APK and the web app, and deploys the web app to
GitHub Pages.

## Regenerating things

```bash
dart run build_runner build                 # Drift
flutter gen-l10n                            # lib/l10n/app_*.arb
dart run pigeon --input pigeons/host_api.dart
dart run drift_dev make-migrations          # after changing a table: bump schemaVersion first
python3 scripts/make_icons.py               # launcher and web icons from the adaptive icon
scripts/record_demo.sh                      # docs/demo.gif (emulator, see the script)
```

## Known limitations

- Tapping **Done** on a reminder while the app is closed saves the check-in, but
  the home-screen widget shows it only after the app next opens. The background
  isolate that handles the button has no host API.
- The web build has no reminders or widget, and iOS isn't set up.

## License

[MIT](LICENSE) © 2026 Namdev Londhe
