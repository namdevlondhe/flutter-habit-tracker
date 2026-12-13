// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Habits';

  @override
  String get navToday => 'Today';

  @override
  String get navInsights => 'Insights';

  @override
  String get navWorkouts => 'Workouts';

  @override
  String get navSettings => 'Settings';

  @override
  String get todayTitle => 'Today';

  @override
  String get backToToday => 'Today';

  @override
  String dayProgress(int done, int total) {
    return '$done of $total done';
  }

  @override
  String get allDoneTitle => 'All done';

  @override
  String get allDoneBody => 'Every habit for the day is ticked off.';

  @override
  String keepGoingBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count habits to go.',
      one: 'One habit to go.',
    );
    return '$_temp0';
  }

  @override
  String atRiskBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count streaks end tonight unless you keep them going.',
      one: 'One streak ends tonight unless you keep it going.',
    );
    return '$_temp0';
  }

  @override
  String get nothingDueTitle => 'Nothing due';

  @override
  String get nothingDueBody => 'No habit is scheduled for this day.';

  @override
  String get pastDayBody => 'Changes here update your streaks.';

  @override
  String get otherHabits => 'Not due';

  @override
  String get newHabit => 'New habit';

  @override
  String get emptyTitle => 'Start small';

  @override
  String get emptyBody =>
      'Add one habit you want to keep, or look around with ten weeks of sample history.';

  @override
  String get loadSample => 'Try with sample data';

  @override
  String streakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
      zero: 'No streak',
    );
    return '$_temp0';
  }

  @override
  String streakWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weeks',
      one: '1 week',
      zero: 'No streak',
    );
    return '$_temp0';
  }

  @override
  String weekProgress(int done, int target) {
    return '$done of $target this week';
  }

  @override
  String countProgress(int amount, int target, String unit) {
    return '$amount / $target $unit';
  }

  @override
  String minutesProgress(int amount, int target) {
    return '$amount / $target min';
  }

  @override
  String fromWorkouts(int minutes) {
    return '$minutes min from workouts';
  }

  @override
  String get defaultUnit => 'times';

  @override
  String get restDay => 'Rest day';

  @override
  String markDone(String name) {
    return 'Mark $name done';
  }

  @override
  String markNotDone(String name) {
    return 'Mark $name not done';
  }

  @override
  String addOne(String name) {
    return 'Add one to $name';
  }

  @override
  String logMinutes(String name) {
    return 'Log minutes for $name';
  }

  @override
  String undone(String name) {
    return '$name is not done';
  }

  @override
  String get undo => 'Undo';

  @override
  String restDaySet(String name) {
    return 'Rest day for $name: the streak is safe';
  }

  @override
  String amountSheetTitle(String name, String date) {
    return '$name on $date';
  }

  @override
  String get doneSwitch => 'Done';

  @override
  String get restDaySwitch => 'Rest day';

  @override
  String get restDayHint =>
      'Sick, travelling or resting: the day doesn\'t count against your streak.';

  @override
  String get decrease => 'Less';

  @override
  String get increase => 'More';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get edit => 'Edit';

  @override
  String get currentStreak => 'Streak';

  @override
  String get bestStreak => 'Best';

  @override
  String get last30Days => 'Last 30 days';

  @override
  String get timesDone => 'Times done';

  @override
  String get calendarHint => 'Tap a day to change it.';

  @override
  String get previousMonth => 'Previous month';

  @override
  String get nextMonth => 'Next month';

  @override
  String get weeklyChart => 'Last 12 weeks';

  @override
  String get scheduleDaily => 'Every day';

  @override
  String scheduleTimesPerWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count times a week',
      two: 'Twice a week',
      one: 'Once a week',
    );
    return '$_temp0';
  }

  @override
  String reminderAt(String time) {
    return 'Reminder at $time';
  }

  @override
  String get noReminder => 'No reminder';

  @override
  String goalCount(int target, String unit) {
    return '$target $unit a day';
  }

  @override
  String goalMinutes(int target) {
    return '$target min a day';
  }

  @override
  String get linkedWorkouts => 'Workout minutes count towards it';

  @override
  String startedOn(String date) {
    return 'Tracking since $date';
  }

  @override
  String get archive => 'Archive';

  @override
  String get unarchive => 'Restore';

  @override
  String get archivedBanner => 'Archived: it no longer appears on Today.';

  @override
  String deleteHabitTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String get deleteHabitBody =>
      'Its whole history goes too. Archive it instead to keep the history.';

  @override
  String get habitNotFound => 'This habit no longer exists.';

  @override
  String get markDoneState => 'done';

  @override
  String get markPartialState => 'partly done';

  @override
  String get markSkippedState => 'rest day';

  @override
  String get markMissedState => 'missed';

  @override
  String get markOpenState => 'not done yet';

  @override
  String get markNotDueState => 'not due';

  @override
  String weekBar(String date, int count) {
    return 'Week of $date: $count done';
  }

  @override
  String get moreActions => 'More';

  @override
  String get editHabitTitle => 'Edit habit';

  @override
  String get nameLabel => 'Name';

  @override
  String get nameHint => 'Drink water';

  @override
  String get nameRequired => 'Give it a name';

  @override
  String get iconLabel => 'Icon';

  @override
  String get colorLabel => 'Colour';

  @override
  String colorName(int index) {
    return 'Colour $index';
  }

  @override
  String get measureLabel => 'Measure';

  @override
  String get kindCheck => 'Done';

  @override
  String get kindCount => 'Count';

  @override
  String get kindMinutes => 'Minutes';

  @override
  String get targetLabel => 'Daily target';

  @override
  String get unitLabel => 'Unit';

  @override
  String get unitHint => 'glasses';

  @override
  String get scheduleLabel => 'When';

  @override
  String get scheduleOnDays => 'Some days';

  @override
  String get schedulePerWeek => 'Per week';

  @override
  String get pickDays => 'Pick at least one day';

  @override
  String get timesPerWeekLabel => 'Times a week';

  @override
  String get reminderLabel => 'Reminder';

  @override
  String get reminderOff => 'Off';

  @override
  String get remindersOnlyAndroid => 'Reminders work in the Android app.';

  @override
  String get linkWorkoutsLabel => 'Count workout minutes';

  @override
  String get linkWorkoutsHint => 'Logged workouts add their minutes to this habit.';

  @override
  String get insightsTitle => 'Insights';

  @override
  String rangeDays(int count) {
    return '$count days';
  }

  @override
  String get completion => 'Completion';

  @override
  String get checkIns => 'Check-ins';

  @override
  String get perfectDays => 'Perfect days';

  @override
  String get bestDay => 'Best day';

  @override
  String get heatmapTitle => 'Last 26 weeks';

  @override
  String get heatmapLess => 'Less';

  @override
  String get heatmapMore => 'More';

  @override
  String heatmapCell(String date, int done, int due) {
    return '$date: $done of $due';
  }

  @override
  String get byWeekday => 'By weekday';

  @override
  String get perHabit => 'Habits';

  @override
  String get noInsights => 'Nothing to show yet. Check in for a few days and come back.';

  @override
  String get workoutsTitle => 'Workouts';

  @override
  String get intervalTimer => 'Interval timer';

  @override
  String get logWorkout => 'Log workout';

  @override
  String get thisWeek => 'This week';

  @override
  String minutesShort(int minutes) {
    return '$minutes min';
  }

  @override
  String workoutCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count workouts',
      one: '1 workout',
      zero: 'No workouts',
    );
    return '$_temp0';
  }

  @override
  String get weeklyMinutes => 'Minutes per week';

  @override
  String get noWorkouts => 'No workouts yet. Start the interval timer or log one you did.';

  @override
  String calories(int kcal) {
    return '≈ $kcal kcal';
  }

  @override
  String roundsDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rounds',
      one: '1 round',
    );
    return '$_temp0';
  }

  @override
  String get workoutDeleted => 'Workout deleted';

  @override
  String get workoutRun => 'Run';

  @override
  String get workoutWalk => 'Walk';

  @override
  String get workoutCycle => 'Cycle';

  @override
  String get workoutStrength => 'Strength';

  @override
  String get workoutYoga => 'Yoga';

  @override
  String get workoutHiit => 'HIIT';

  @override
  String get workoutSwim => 'Swim';

  @override
  String get workoutOther => 'Other';

  @override
  String get typeLabel => 'Type';

  @override
  String get durationLabel => 'Duration';

  @override
  String get startedLabel => 'Started';

  @override
  String get noteLabel => 'Note';

  @override
  String get presetsLabel => 'Presets';

  @override
  String get workLabel => 'Work';

  @override
  String get restLabel => 'Rest';

  @override
  String get roundsLabel => 'Rounds';

  @override
  String totalTime(String time) {
    return 'Total $time';
  }

  @override
  String get start => 'Start';

  @override
  String get pause => 'Pause';

  @override
  String get resume => 'Resume';

  @override
  String get skip => 'Skip';

  @override
  String get finish => 'Finish';

  @override
  String get phaseWarmup => 'Warm up';

  @override
  String get phaseWork => 'Work';

  @override
  String get phaseRest => 'Rest';

  @override
  String get phaseCooldown => 'Cool down';

  @override
  String get phaseDone => 'Done';

  @override
  String roundOf(int round, int rounds) {
    return 'Round $round of $rounds';
  }

  @override
  String get saveWorkoutTitle => 'Save this workout?';

  @override
  String saveWorkoutBody(String time, String type) {
    return '$time of $type.';
  }

  @override
  String get discard => 'Discard';

  @override
  String get workoutSaved => 'Workout saved';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get themeLabel => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get dynamicColorLabel => 'Wallpaper colours';

  @override
  String get dynamicColorHint => 'Android 12 and later';

  @override
  String get firstWeekdayLabel => 'Week starts on';

  @override
  String get weightLabel => 'Weight';

  @override
  String get weightHint => 'For workout calorie estimates';

  @override
  String get weightUnset => 'Not set';

  @override
  String weightValue(String kg) {
    return '$kg kg';
  }

  @override
  String get weightDialogLabel => 'Weight in kg';

  @override
  String get clear => 'Clear';

  @override
  String get remindersLabel => 'Reminders';

  @override
  String get remindersHint => 'A notification at each habit\'s reminder time';

  @override
  String get remindersBlocked =>
      'Notifications are blocked for this app. Allow them in Android settings.';

  @override
  String get allowNotifications => 'Allow';

  @override
  String get onTimeLabel => 'On-time reminders';

  @override
  String get onTimeHint => 'Without this, Android may deliver reminders up to an hour late.';

  @override
  String get widgetLabel => 'Home-screen widget';

  @override
  String get widgetHint =>
      'Long-press your home screen, pick Widgets and add Habits to tick off habits without opening the app.';

  @override
  String get archivedHabits => 'Archived habits';

  @override
  String get noArchived => 'No archived habits.';

  @override
  String get sampleDataLabel => 'Load sample data';

  @override
  String get sampleDataHint =>
      'Replaces your habits and workouts with ten weeks of example history';

  @override
  String get sampleDataConfirm => 'Replace all habits and workouts with sample data?';

  @override
  String get replace => 'Replace';

  @override
  String get aboutLabel => 'About';

  @override
  String get aboutBody =>
      'A habit and workout tracker built with Flutter. The code is open source.';

  @override
  String get reminderChannelName => 'Habit reminders';

  @override
  String get reminderChannelDescription => 'A nudge at each habit\'s reminder time';

  @override
  String get reminderDone => 'Done';

  @override
  String get reminderBodyCheck => 'Tap Done once it\'s done.';

  @override
  String reminderBodyAmount(int target, String unit) {
    return 'Today\'s goal: $target $unit';
  }

  @override
  String reminderBodyMinutes(int target) {
    return 'Today\'s goal: $target min';
  }

  @override
  String get widgetTitle => 'Today';

  @override
  String get widgetEmpty => 'Nothing due today';

  @override
  String get widgetStale => 'Open Habits to start the day';

  @override
  String get errorTitle => 'Something went wrong';

  @override
  String get retry => 'Try again';
}
