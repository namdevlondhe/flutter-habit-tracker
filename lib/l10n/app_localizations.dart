import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[delegate, ...GlobalMaterialLocalizations.delegates];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en'), Locale('hi')];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Habits'**
  String get appTitle;

  /// No description provided for @navToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get navToday;

  /// No description provided for @navInsights.
  ///
  /// In en, this message translates to:
  /// **'Insights'**
  String get navInsights;

  /// No description provided for @navWorkouts.
  ///
  /// In en, this message translates to:
  /// **'Workouts'**
  String get navWorkouts;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @todayTitle.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get todayTitle;

  /// No description provided for @backToToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get backToToday;

  /// No description provided for @dayProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} done'**
  String dayProgress(int done, int total);

  /// No description provided for @allDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'All done'**
  String get allDoneTitle;

  /// No description provided for @allDoneBody.
  ///
  /// In en, this message translates to:
  /// **'Every habit for the day is ticked off.'**
  String get allDoneBody;

  /// No description provided for @keepGoingBody.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{One habit to go.} other{{count} habits to go.}}'**
  String keepGoingBody(int count);

  /// No description provided for @atRiskBody.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{One streak ends tonight unless you keep it going.} other{{count} streaks end tonight unless you keep them going.}}'**
  String atRiskBody(int count);

  /// No description provided for @nothingDueTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing due'**
  String get nothingDueTitle;

  /// No description provided for @nothingDueBody.
  ///
  /// In en, this message translates to:
  /// **'No habit is scheduled for this day.'**
  String get nothingDueBody;

  /// No description provided for @pastDayBody.
  ///
  /// In en, this message translates to:
  /// **'Changes here update your streaks.'**
  String get pastDayBody;

  /// No description provided for @otherHabits.
  ///
  /// In en, this message translates to:
  /// **'Not due'**
  String get otherHabits;

  /// No description provided for @newHabit.
  ///
  /// In en, this message translates to:
  /// **'New habit'**
  String get newHabit;

  /// No description provided for @emptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Start small'**
  String get emptyTitle;

  /// No description provided for @emptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add one habit you want to keep, or look around with ten weeks of sample history.'**
  String get emptyBody;

  /// No description provided for @loadSample.
  ///
  /// In en, this message translates to:
  /// **'Try with sample data'**
  String get loadSample;

  /// No description provided for @streakDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No streak} =1{1 day} other{{count} days}}'**
  String streakDays(int count);

  /// No description provided for @streakWeeks.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No streak} =1{1 week} other{{count} weeks}}'**
  String streakWeeks(int count);

  /// No description provided for @weekProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {target} this week'**
  String weekProgress(int done, int target);

  /// No description provided for @countProgress.
  ///
  /// In en, this message translates to:
  /// **'{amount} / {target} {unit}'**
  String countProgress(int amount, int target, String unit);

  /// No description provided for @minutesProgress.
  ///
  /// In en, this message translates to:
  /// **'{amount} / {target} min'**
  String minutesProgress(int amount, int target);

  /// No description provided for @fromWorkouts.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min from workouts'**
  String fromWorkouts(int minutes);

  /// No description provided for @defaultUnit.
  ///
  /// In en, this message translates to:
  /// **'times'**
  String get defaultUnit;

  /// No description provided for @restDay.
  ///
  /// In en, this message translates to:
  /// **'Rest day'**
  String get restDay;

  /// No description provided for @markDone.
  ///
  /// In en, this message translates to:
  /// **'Mark {name} done'**
  String markDone(String name);

  /// No description provided for @markNotDone.
  ///
  /// In en, this message translates to:
  /// **'Mark {name} not done'**
  String markNotDone(String name);

  /// No description provided for @addOne.
  ///
  /// In en, this message translates to:
  /// **'Add one to {name}'**
  String addOne(String name);

  /// No description provided for @logMinutes.
  ///
  /// In en, this message translates to:
  /// **'Log minutes for {name}'**
  String logMinutes(String name);

  /// No description provided for @undone.
  ///
  /// In en, this message translates to:
  /// **'{name} is not done'**
  String undone(String name);

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @restDaySet.
  ///
  /// In en, this message translates to:
  /// **'Rest day for {name}: the streak is safe'**
  String restDaySet(String name);

  /// No description provided for @amountSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'{name} on {date}'**
  String amountSheetTitle(String name, String date);

  /// No description provided for @doneSwitch.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get doneSwitch;

  /// No description provided for @restDaySwitch.
  ///
  /// In en, this message translates to:
  /// **'Rest day'**
  String get restDaySwitch;

  /// No description provided for @restDayHint.
  ///
  /// In en, this message translates to:
  /// **'Sick, travelling or resting: the day doesn\'t count against your streak.'**
  String get restDayHint;

  /// No description provided for @decrease.
  ///
  /// In en, this message translates to:
  /// **'Less'**
  String get decrease;

  /// No description provided for @increase.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get increase;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @currentStreak.
  ///
  /// In en, this message translates to:
  /// **'Streak'**
  String get currentStreak;

  /// No description provided for @bestStreak.
  ///
  /// In en, this message translates to:
  /// **'Best'**
  String get bestStreak;

  /// No description provided for @last30Days.
  ///
  /// In en, this message translates to:
  /// **'Last 30 days'**
  String get last30Days;

  /// No description provided for @timesDone.
  ///
  /// In en, this message translates to:
  /// **'Times done'**
  String get timesDone;

  /// No description provided for @calendarHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a day to change it.'**
  String get calendarHint;

  /// No description provided for @previousMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get previousMonth;

  /// No description provided for @nextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get nextMonth;

  /// No description provided for @weeklyChart.
  ///
  /// In en, this message translates to:
  /// **'Last 12 weeks'**
  String get weeklyChart;

  /// No description provided for @scheduleDaily.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get scheduleDaily;

  /// No description provided for @scheduleTimesPerWeek.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Once a week} =2{Twice a week} other{{count} times a week}}'**
  String scheduleTimesPerWeek(int count);

  /// No description provided for @reminderAt.
  ///
  /// In en, this message translates to:
  /// **'Reminder at {time}'**
  String reminderAt(String time);

  /// No description provided for @noReminder.
  ///
  /// In en, this message translates to:
  /// **'No reminder'**
  String get noReminder;

  /// No description provided for @goalCount.
  ///
  /// In en, this message translates to:
  /// **'{target} {unit} a day'**
  String goalCount(int target, String unit);

  /// No description provided for @goalMinutes.
  ///
  /// In en, this message translates to:
  /// **'{target} min a day'**
  String goalMinutes(int target);

  /// No description provided for @linkedWorkouts.
  ///
  /// In en, this message translates to:
  /// **'Workout minutes count towards it'**
  String get linkedWorkouts;

  /// No description provided for @startedOn.
  ///
  /// In en, this message translates to:
  /// **'Tracking since {date}'**
  String startedOn(String date);

  /// No description provided for @archive.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get archive;

  /// No description provided for @unarchive.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get unarchive;

  /// No description provided for @archivedBanner.
  ///
  /// In en, this message translates to:
  /// **'Archived: it no longer appears on Today.'**
  String get archivedBanner;

  /// No description provided for @deleteHabitTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String deleteHabitTitle(String name);

  /// No description provided for @deleteHabitBody.
  ///
  /// In en, this message translates to:
  /// **'Its whole history goes too. Archive it instead to keep the history.'**
  String get deleteHabitBody;

  /// No description provided for @habitNotFound.
  ///
  /// In en, this message translates to:
  /// **'This habit no longer exists.'**
  String get habitNotFound;

  /// No description provided for @markDoneState.
  ///
  /// In en, this message translates to:
  /// **'done'**
  String get markDoneState;

  /// No description provided for @markPartialState.
  ///
  /// In en, this message translates to:
  /// **'partly done'**
  String get markPartialState;

  /// No description provided for @markSkippedState.
  ///
  /// In en, this message translates to:
  /// **'rest day'**
  String get markSkippedState;

  /// No description provided for @markMissedState.
  ///
  /// In en, this message translates to:
  /// **'missed'**
  String get markMissedState;

  /// No description provided for @markOpenState.
  ///
  /// In en, this message translates to:
  /// **'not done yet'**
  String get markOpenState;

  /// No description provided for @markNotDueState.
  ///
  /// In en, this message translates to:
  /// **'not due'**
  String get markNotDueState;

  /// No description provided for @weekBar.
  ///
  /// In en, this message translates to:
  /// **'Week of {date}: {count} done'**
  String weekBar(String date, int count);

  /// No description provided for @moreActions.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get moreActions;

  /// No description provided for @editHabitTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit habit'**
  String get editHabitTitle;

  /// No description provided for @nameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get nameLabel;

  /// No description provided for @nameHint.
  ///
  /// In en, this message translates to:
  /// **'Drink water'**
  String get nameHint;

  /// No description provided for @nameRequired.
  ///
  /// In en, this message translates to:
  /// **'Give it a name'**
  String get nameRequired;

  /// No description provided for @iconLabel.
  ///
  /// In en, this message translates to:
  /// **'Icon'**
  String get iconLabel;

  /// No description provided for @colorLabel.
  ///
  /// In en, this message translates to:
  /// **'Colour'**
  String get colorLabel;

  /// No description provided for @colorName.
  ///
  /// In en, this message translates to:
  /// **'Colour {index}'**
  String colorName(int index);

  /// No description provided for @measureLabel.
  ///
  /// In en, this message translates to:
  /// **'Measure'**
  String get measureLabel;

  /// No description provided for @kindCheck.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get kindCheck;

  /// No description provided for @kindCount.
  ///
  /// In en, this message translates to:
  /// **'Count'**
  String get kindCount;

  /// No description provided for @kindMinutes.
  ///
  /// In en, this message translates to:
  /// **'Minutes'**
  String get kindMinutes;

  /// No description provided for @targetLabel.
  ///
  /// In en, this message translates to:
  /// **'Daily target'**
  String get targetLabel;

  /// No description provided for @unitLabel.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get unitLabel;

  /// No description provided for @unitHint.
  ///
  /// In en, this message translates to:
  /// **'glasses'**
  String get unitHint;

  /// No description provided for @scheduleLabel.
  ///
  /// In en, this message translates to:
  /// **'When'**
  String get scheduleLabel;

  /// No description provided for @scheduleOnDays.
  ///
  /// In en, this message translates to:
  /// **'Some days'**
  String get scheduleOnDays;

  /// No description provided for @schedulePerWeek.
  ///
  /// In en, this message translates to:
  /// **'Per week'**
  String get schedulePerWeek;

  /// No description provided for @pickDays.
  ///
  /// In en, this message translates to:
  /// **'Pick at least one day'**
  String get pickDays;

  /// No description provided for @timesPerWeekLabel.
  ///
  /// In en, this message translates to:
  /// **'Times a week'**
  String get timesPerWeekLabel;

  /// No description provided for @reminderLabel.
  ///
  /// In en, this message translates to:
  /// **'Reminder'**
  String get reminderLabel;

  /// No description provided for @reminderOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get reminderOff;

  /// No description provided for @remindersOnlyAndroid.
  ///
  /// In en, this message translates to:
  /// **'Reminders work in the Android app.'**
  String get remindersOnlyAndroid;

  /// No description provided for @linkWorkoutsLabel.
  ///
  /// In en, this message translates to:
  /// **'Count workout minutes'**
  String get linkWorkoutsLabel;

  /// No description provided for @linkWorkoutsHint.
  ///
  /// In en, this message translates to:
  /// **'Logged workouts add their minutes to this habit.'**
  String get linkWorkoutsHint;

  /// No description provided for @insightsTitle.
  ///
  /// In en, this message translates to:
  /// **'Insights'**
  String get insightsTitle;

  /// No description provided for @rangeDays.
  ///
  /// In en, this message translates to:
  /// **'{count} days'**
  String rangeDays(int count);

  /// No description provided for @completion.
  ///
  /// In en, this message translates to:
  /// **'Completion'**
  String get completion;

  /// No description provided for @checkIns.
  ///
  /// In en, this message translates to:
  /// **'Check-ins'**
  String get checkIns;

  /// No description provided for @perfectDays.
  ///
  /// In en, this message translates to:
  /// **'Perfect days'**
  String get perfectDays;

  /// No description provided for @bestDay.
  ///
  /// In en, this message translates to:
  /// **'Best day'**
  String get bestDay;

  /// No description provided for @heatmapTitle.
  ///
  /// In en, this message translates to:
  /// **'Last 26 weeks'**
  String get heatmapTitle;

  /// No description provided for @heatmapLess.
  ///
  /// In en, this message translates to:
  /// **'Less'**
  String get heatmapLess;

  /// No description provided for @heatmapMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get heatmapMore;

  /// No description provided for @heatmapCell.
  ///
  /// In en, this message translates to:
  /// **'{date}: {done} of {due}'**
  String heatmapCell(String date, int done, int due);

  /// No description provided for @byWeekday.
  ///
  /// In en, this message translates to:
  /// **'By weekday'**
  String get byWeekday;

  /// No description provided for @perHabit.
  ///
  /// In en, this message translates to:
  /// **'Habits'**
  String get perHabit;

  /// No description provided for @noInsights.
  ///
  /// In en, this message translates to:
  /// **'Nothing to show yet. Check in for a few days and come back.'**
  String get noInsights;

  /// No description provided for @workoutsTitle.
  ///
  /// In en, this message translates to:
  /// **'Workouts'**
  String get workoutsTitle;

  /// No description provided for @intervalTimer.
  ///
  /// In en, this message translates to:
  /// **'Interval timer'**
  String get intervalTimer;

  /// No description provided for @logWorkout.
  ///
  /// In en, this message translates to:
  /// **'Log workout'**
  String get logWorkout;

  /// No description provided for @thisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get thisWeek;

  /// No description provided for @minutesShort.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String minutesShort(int minutes);

  /// No description provided for @workoutCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No workouts} =1{1 workout} other{{count} workouts}}'**
  String workoutCount(int count);

  /// No description provided for @weeklyMinutes.
  ///
  /// In en, this message translates to:
  /// **'Minutes per week'**
  String get weeklyMinutes;

  /// No description provided for @noWorkouts.
  ///
  /// In en, this message translates to:
  /// **'No workouts yet. Start the interval timer or log one you did.'**
  String get noWorkouts;

  /// No description provided for @calories.
  ///
  /// In en, this message translates to:
  /// **'≈ {kcal} kcal'**
  String calories(int kcal);

  /// No description provided for @roundsDone.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 round} other{{count} rounds}}'**
  String roundsDone(int count);

  /// No description provided for @workoutDeleted.
  ///
  /// In en, this message translates to:
  /// **'Workout deleted'**
  String get workoutDeleted;

  /// No description provided for @workoutRun.
  ///
  /// In en, this message translates to:
  /// **'Run'**
  String get workoutRun;

  /// No description provided for @workoutWalk.
  ///
  /// In en, this message translates to:
  /// **'Walk'**
  String get workoutWalk;

  /// No description provided for @workoutCycle.
  ///
  /// In en, this message translates to:
  /// **'Cycle'**
  String get workoutCycle;

  /// No description provided for @workoutStrength.
  ///
  /// In en, this message translates to:
  /// **'Strength'**
  String get workoutStrength;

  /// No description provided for @workoutYoga.
  ///
  /// In en, this message translates to:
  /// **'Yoga'**
  String get workoutYoga;

  /// No description provided for @workoutHiit.
  ///
  /// In en, this message translates to:
  /// **'HIIT'**
  String get workoutHiit;

  /// No description provided for @workoutSwim.
  ///
  /// In en, this message translates to:
  /// **'Swim'**
  String get workoutSwim;

  /// No description provided for @workoutOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get workoutOther;

  /// No description provided for @typeLabel.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get typeLabel;

  /// No description provided for @durationLabel.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get durationLabel;

  /// No description provided for @startedLabel.
  ///
  /// In en, this message translates to:
  /// **'Started'**
  String get startedLabel;

  /// No description provided for @noteLabel.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get noteLabel;

  /// No description provided for @presetsLabel.
  ///
  /// In en, this message translates to:
  /// **'Presets'**
  String get presetsLabel;

  /// No description provided for @workLabel.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get workLabel;

  /// No description provided for @restLabel.
  ///
  /// In en, this message translates to:
  /// **'Rest'**
  String get restLabel;

  /// No description provided for @roundsLabel.
  ///
  /// In en, this message translates to:
  /// **'Rounds'**
  String get roundsLabel;

  /// No description provided for @totalTime.
  ///
  /// In en, this message translates to:
  /// **'Total {time}'**
  String totalTime(String time);

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// No description provided for @pause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pause;

  /// No description provided for @resume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get resume;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @finish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get finish;

  /// No description provided for @phaseWarmup.
  ///
  /// In en, this message translates to:
  /// **'Warm up'**
  String get phaseWarmup;

  /// No description provided for @phaseWork.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get phaseWork;

  /// No description provided for @phaseRest.
  ///
  /// In en, this message translates to:
  /// **'Rest'**
  String get phaseRest;

  /// No description provided for @phaseCooldown.
  ///
  /// In en, this message translates to:
  /// **'Cool down'**
  String get phaseCooldown;

  /// No description provided for @phaseDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get phaseDone;

  /// No description provided for @roundOf.
  ///
  /// In en, this message translates to:
  /// **'Round {round} of {rounds}'**
  String roundOf(int round, int rounds);

  /// No description provided for @saveWorkoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Save this workout?'**
  String get saveWorkoutTitle;

  /// No description provided for @saveWorkoutBody.
  ///
  /// In en, this message translates to:
  /// **'{time} of {type}.'**
  String saveWorkoutBody(String time, String type);

  /// No description provided for @discard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discard;

  /// No description provided for @workoutSaved.
  ///
  /// In en, this message translates to:
  /// **'Workout saved'**
  String get workoutSaved;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @themeLabel.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get themeLabel;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @dynamicColorLabel.
  ///
  /// In en, this message translates to:
  /// **'Wallpaper colours'**
  String get dynamicColorLabel;

  /// No description provided for @dynamicColorHint.
  ///
  /// In en, this message translates to:
  /// **'Android 12 and later'**
  String get dynamicColorHint;

  /// No description provided for @firstWeekdayLabel.
  ///
  /// In en, this message translates to:
  /// **'Week starts on'**
  String get firstWeekdayLabel;

  /// No description provided for @weightLabel.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get weightLabel;

  /// No description provided for @weightHint.
  ///
  /// In en, this message translates to:
  /// **'For workout calorie estimates'**
  String get weightHint;

  /// No description provided for @weightUnset.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get weightUnset;

  /// No description provided for @weightValue.
  ///
  /// In en, this message translates to:
  /// **'{kg} kg'**
  String weightValue(String kg);

  /// No description provided for @weightDialogLabel.
  ///
  /// In en, this message translates to:
  /// **'Weight in kg'**
  String get weightDialogLabel;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @remindersLabel.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get remindersLabel;

  /// No description provided for @remindersHint.
  ///
  /// In en, this message translates to:
  /// **'A notification at each habit\'s reminder time'**
  String get remindersHint;

  /// No description provided for @remindersBlocked.
  ///
  /// In en, this message translates to:
  /// **'Notifications are blocked for this app. Allow them in Android settings.'**
  String get remindersBlocked;

  /// No description provided for @allowNotifications.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get allowNotifications;

  /// No description provided for @onTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'On-time reminders'**
  String get onTimeLabel;

  /// No description provided for @onTimeHint.
  ///
  /// In en, this message translates to:
  /// **'Without this, Android may deliver reminders up to an hour late.'**
  String get onTimeHint;

  /// No description provided for @widgetLabel.
  ///
  /// In en, this message translates to:
  /// **'Home-screen widget'**
  String get widgetLabel;

  /// No description provided for @widgetHint.
  ///
  /// In en, this message translates to:
  /// **'Long-press your home screen, pick Widgets and add Habits to tick off habits without opening the app.'**
  String get widgetHint;

  /// No description provided for @archivedHabits.
  ///
  /// In en, this message translates to:
  /// **'Archived habits'**
  String get archivedHabits;

  /// No description provided for @noArchived.
  ///
  /// In en, this message translates to:
  /// **'No archived habits.'**
  String get noArchived;

  /// No description provided for @sampleDataLabel.
  ///
  /// In en, this message translates to:
  /// **'Load sample data'**
  String get sampleDataLabel;

  /// No description provided for @sampleDataHint.
  ///
  /// In en, this message translates to:
  /// **'Replaces your habits and workouts with ten weeks of example history'**
  String get sampleDataHint;

  /// No description provided for @sampleDataConfirm.
  ///
  /// In en, this message translates to:
  /// **'Replace all habits and workouts with sample data?'**
  String get sampleDataConfirm;

  /// No description provided for @replace.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get replace;

  /// No description provided for @aboutLabel.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutLabel;

  /// No description provided for @aboutBody.
  ///
  /// In en, this message translates to:
  /// **'A habit and workout tracker built with Flutter. The code is open source.'**
  String get aboutBody;

  /// No description provided for @reminderChannelName.
  ///
  /// In en, this message translates to:
  /// **'Habit reminders'**
  String get reminderChannelName;

  /// No description provided for @reminderChannelDescription.
  ///
  /// In en, this message translates to:
  /// **'A nudge at each habit\'s reminder time'**
  String get reminderChannelDescription;

  /// No description provided for @reminderDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get reminderDone;

  /// No description provided for @reminderBodyCheck.
  ///
  /// In en, this message translates to:
  /// **'Tap Done once it\'s done.'**
  String get reminderBodyCheck;

  /// No description provided for @reminderBodyAmount.
  ///
  /// In en, this message translates to:
  /// **'Today\'s goal: {target} {unit}'**
  String reminderBodyAmount(int target, String unit);

  /// No description provided for @reminderBodyMinutes.
  ///
  /// In en, this message translates to:
  /// **'Today\'s goal: {target} min'**
  String reminderBodyMinutes(int target);

  /// No description provided for @widgetTitle.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get widgetTitle;

  /// No description provided for @widgetEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing due today'**
  String get widgetEmpty;

  /// No description provided for @widgetStale.
  ///
  /// In en, this message translates to:
  /// **'Open Habits to start the day'**
  String get widgetStale;

  /// No description provided for @errorTitle.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get errorTitle;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'hi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'hi':
      return AppLocalizationsHi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
