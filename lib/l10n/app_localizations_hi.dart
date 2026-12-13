// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appTitle => 'आदतें';

  @override
  String get navToday => 'आज';

  @override
  String get navInsights => 'आँकड़े';

  @override
  String get navWorkouts => 'वर्कआउट';

  @override
  String get navSettings => 'सेटिंग्स';

  @override
  String get todayTitle => 'आज';

  @override
  String get backToToday => 'आज';

  @override
  String dayProgress(int done, int total) {
    return '$total में से $done पूरे';
  }

  @override
  String get allDoneTitle => 'सब पूरा';

  @override
  String get allDoneBody => 'इस दिन की हर आदत पूरी हो गई।';

  @override
  String keepGoingBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count आदतें बाकी हैं।',
      one: 'एक आदत बाकी है।',
    );
    return '$_temp0';
  }

  @override
  String atRiskBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'आज रात $count सिलसिले टूट जाएँगे, जब तक आप उन्हें जारी न रखें।',
      one: 'आज रात एक सिलसिला टूट जाएगा, जब तक आप उसे जारी न रखें।',
    );
    return '$_temp0';
  }

  @override
  String get nothingDueTitle => 'कुछ बाकी नहीं';

  @override
  String get nothingDueBody => 'इस दिन के लिए कोई आदत तय नहीं है।';

  @override
  String get pastDayBody => 'यहाँ किए बदलाव आपके सिलसिलों को बदलते हैं।';

  @override
  String get otherHabits => 'आज के लिए नहीं';

  @override
  String get newHabit => 'नई आदत';

  @override
  String get emptyTitle => 'छोटे से शुरू करें';

  @override
  String get emptyBody =>
      'कोई एक आदत जोड़ें जिसे आप बनाए रखना चाहते हैं, या दस हफ़्तों के नमूना इतिहास के साथ ऐप देखें।';

  @override
  String get loadSample => 'नमूना डेटा से आज़माएँ';

  @override
  String streakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिन',
      one: '1 दिन',
      zero: 'कोई सिलसिला नहीं',
    );
    return '$_temp0';
  }

  @override
  String streakWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count हफ़्ते',
      one: '1 हफ़्ता',
      zero: 'कोई सिलसिला नहीं',
    );
    return '$_temp0';
  }

  @override
  String weekProgress(int done, int target) {
    return 'इस हफ़्ते $target में से $done';
  }

  @override
  String countProgress(int amount, int target, String unit) {
    return '$amount / $target $unit';
  }

  @override
  String minutesProgress(int amount, int target) {
    return '$amount / $target मिनट';
  }

  @override
  String fromWorkouts(int minutes) {
    return 'वर्कआउट से $minutes मिनट';
  }

  @override
  String get defaultUnit => 'बार';

  @override
  String get restDay => 'आराम का दिन';

  @override
  String markDone(String name) {
    return '$name को पूरा करें';
  }

  @override
  String markNotDone(String name) {
    return '$name को अधूरा करें';
  }

  @override
  String addOne(String name) {
    return '$name में एक जोड़ें';
  }

  @override
  String logMinutes(String name) {
    return '$name के मिनट दर्ज करें';
  }

  @override
  String undone(String name) {
    return '$name अधूरा है';
  }

  @override
  String get undo => 'वापस लें';

  @override
  String restDaySet(String name) {
    return '$name के लिए आराम का दिन: सिलसिला सुरक्षित है';
  }

  @override
  String amountSheetTitle(String name, String date) {
    return '$date को $name';
  }

  @override
  String get doneSwitch => 'पूरा';

  @override
  String get restDaySwitch => 'आराम का दिन';

  @override
  String get restDayHint =>
      'बीमार हैं, यात्रा में हैं या आराम कर रहे हैं: यह दिन आपके सिलसिले के ख़िलाफ़ नहीं गिना जाएगा।';

  @override
  String get decrease => 'कम';

  @override
  String get increase => 'ज़्यादा';

  @override
  String get save => 'सहेजें';

  @override
  String get cancel => 'रद्द करें';

  @override
  String get delete => 'मिटाएँ';

  @override
  String get edit => 'बदलें';

  @override
  String get currentStreak => 'सिलसिला';

  @override
  String get bestStreak => 'सबसे अच्छा';

  @override
  String get last30Days => 'पिछले 30 दिन';

  @override
  String get timesDone => 'कितनी बार';

  @override
  String get calendarHint => 'किसी दिन को बदलने के लिए उस पर टैप करें।';

  @override
  String get previousMonth => 'पिछला महीना';

  @override
  String get nextMonth => 'अगला महीना';

  @override
  String get weeklyChart => 'पिछले 12 हफ़्ते';

  @override
  String get scheduleDaily => 'हर दिन';

  @override
  String scheduleTimesPerWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'हफ़्ते में $count बार',
      two: 'हफ़्ते में दो बार',
      one: 'हफ़्ते में एक बार',
    );
    return '$_temp0';
  }

  @override
  String reminderAt(String time) {
    return '$time पर याद दिलाएँ';
  }

  @override
  String get noReminder => 'कोई रिमाइंडर नहीं';

  @override
  String goalCount(int target, String unit) {
    return 'रोज़ $target $unit';
  }

  @override
  String goalMinutes(int target) {
    return 'रोज़ $target मिनट';
  }

  @override
  String get linkedWorkouts => 'वर्कआउट के मिनट इसमें गिने जाते हैं';

  @override
  String startedOn(String date) {
    return '$date से ट्रैक हो रहा है';
  }

  @override
  String get archive => 'संग्रह में रखें';

  @override
  String get unarchive => 'वापस लाएँ';

  @override
  String get archivedBanner => 'संग्रह में: यह अब आज की सूची में नहीं दिखता।';

  @override
  String deleteHabitTitle(String name) {
    return '$name मिटाएँ?';
  }

  @override
  String get deleteHabitBody =>
      'इसका पूरा इतिहास भी मिट जाएगा। इतिहास रखने के लिए इसे संग्रह में रखें।';

  @override
  String get habitNotFound => 'यह आदत अब मौजूद नहीं है।';

  @override
  String get markDoneState => 'पूरा';

  @override
  String get markPartialState => 'आंशिक रूप से पूरा';

  @override
  String get markSkippedState => 'आराम का दिन';

  @override
  String get markMissedState => 'छूट गया';

  @override
  String get markOpenState => 'अभी बाकी';

  @override
  String get markNotDueState => 'तय नहीं';

  @override
  String weekBar(String date, int count) {
    return '$date वाला हफ़्ता: $count पूरे';
  }

  @override
  String get moreActions => 'और';

  @override
  String get editHabitTitle => 'आदत बदलें';

  @override
  String get nameLabel => 'नाम';

  @override
  String get nameHint => 'पानी पिएँ';

  @override
  String get nameRequired => 'इसे एक नाम दें';

  @override
  String get iconLabel => 'आइकन';

  @override
  String get colorLabel => 'रंग';

  @override
  String colorName(int index) {
    return 'रंग $index';
  }

  @override
  String get measureLabel => 'माप';

  @override
  String get kindCheck => 'हाँ/नहीं';

  @override
  String get kindCount => 'गिनती';

  @override
  String get kindMinutes => 'मिनट';

  @override
  String get targetLabel => 'रोज़ का लक्ष्य';

  @override
  String get unitLabel => 'इकाई';

  @override
  String get unitHint => 'गिलास';

  @override
  String get scheduleLabel => 'कब';

  @override
  String get scheduleOnDays => 'कुछ दिन';

  @override
  String get schedulePerWeek => 'हर हफ़्ते';

  @override
  String get pickDays => 'कम से कम एक दिन चुनें';

  @override
  String get timesPerWeekLabel => 'हफ़्ते में कितनी बार';

  @override
  String get reminderLabel => 'रिमाइंडर';

  @override
  String get reminderOff => 'बंद';

  @override
  String get remindersOnlyAndroid => 'रिमाइंडर Android ऐप में काम करते हैं।';

  @override
  String get linkWorkoutsLabel => 'वर्कआउट के मिनट गिनें';

  @override
  String get linkWorkoutsHint => 'दर्ज किए गए वर्कआउट अपने मिनट इस आदत में जोड़ते हैं।';

  @override
  String get insightsTitle => 'आँकड़े';

  @override
  String rangeDays(int count) {
    return '$count दिन';
  }

  @override
  String get completion => 'पूर्णता';

  @override
  String get checkIns => 'चेक-इन';

  @override
  String get perfectDays => 'पूरे दिन';

  @override
  String get bestDay => 'सबसे अच्छा दिन';

  @override
  String get heatmapTitle => 'पिछले 26 हफ़्ते';

  @override
  String get heatmapLess => 'कम';

  @override
  String get heatmapMore => 'ज़्यादा';

  @override
  String heatmapCell(String date, int done, int due) {
    return '$date: $due में से $done';
  }

  @override
  String get byWeekday => 'दिन के हिसाब से';

  @override
  String get perHabit => 'आदतें';

  @override
  String get noInsights => 'अभी दिखाने को कुछ नहीं। कुछ दिन चेक-इन करें और फिर देखें।';

  @override
  String get workoutsTitle => 'वर्कआउट';

  @override
  String get intervalTimer => 'इंटरवल टाइमर';

  @override
  String get logWorkout => 'वर्कआउट दर्ज करें';

  @override
  String get thisWeek => 'इस हफ़्ते';

  @override
  String minutesShort(int minutes) {
    return '$minutes मिनट';
  }

  @override
  String workoutCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count वर्कआउट',
      one: '1 वर्कआउट',
      zero: 'कोई वर्कआउट नहीं',
    );
    return '$_temp0';
  }

  @override
  String get weeklyMinutes => 'हर हफ़्ते के मिनट';

  @override
  String get noWorkouts =>
      'अभी कोई वर्कआउट नहीं। इंटरवल टाइमर शुरू करें या किया हुआ वर्कआउट दर्ज करें।';

  @override
  String calories(int kcal) {
    return '≈ $kcal kcal';
  }

  @override
  String roundsDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count राउंड',
      one: '1 राउंड',
    );
    return '$_temp0';
  }

  @override
  String get workoutDeleted => 'वर्कआउट मिटाया गया';

  @override
  String get workoutRun => 'दौड़';

  @override
  String get workoutWalk => 'सैर';

  @override
  String get workoutCycle => 'साइकिल';

  @override
  String get workoutStrength => 'स्ट्रेंथ';

  @override
  String get workoutYoga => 'योग';

  @override
  String get workoutHiit => 'HIIT';

  @override
  String get workoutSwim => 'तैराकी';

  @override
  String get workoutOther => 'अन्य';

  @override
  String get typeLabel => 'प्रकार';

  @override
  String get durationLabel => 'अवधि';

  @override
  String get startedLabel => 'शुरू हुआ';

  @override
  String get noteLabel => 'नोट';

  @override
  String get presetsLabel => 'प्रीसेट';

  @override
  String get workLabel => 'मेहनत';

  @override
  String get restLabel => 'आराम';

  @override
  String get roundsLabel => 'राउंड';

  @override
  String totalTime(String time) {
    return 'कुल $time';
  }

  @override
  String get start => 'शुरू करें';

  @override
  String get pause => 'रोकें';

  @override
  String get resume => 'जारी रखें';

  @override
  String get skip => 'छोड़ें';

  @override
  String get finish => 'ख़त्म करें';

  @override
  String get phaseWarmup => 'वॉर्म-अप';

  @override
  String get phaseWork => 'मेहनत';

  @override
  String get phaseRest => 'आराम';

  @override
  String get phaseCooldown => 'कूल-डाउन';

  @override
  String get phaseDone => 'पूरा';

  @override
  String roundOf(int round, int rounds) {
    return 'राउंड $round / $rounds';
  }

  @override
  String get saveWorkoutTitle => 'यह वर्कआउट सहेजें?';

  @override
  String saveWorkoutBody(String time, String type) {
    return '$type: $time।';
  }

  @override
  String get discard => 'हटाएँ';

  @override
  String get workoutSaved => 'वर्कआउट सहेजा गया';

  @override
  String get settingsTitle => 'सेटिंग्स';

  @override
  String get themeLabel => 'थीम';

  @override
  String get themeSystem => 'सिस्टम';

  @override
  String get themeLight => 'हल्की';

  @override
  String get themeDark => 'गहरी';

  @override
  String get dynamicColorLabel => 'वॉलपेपर के रंग';

  @override
  String get dynamicColorHint => 'Android 12 और उसके बाद';

  @override
  String get firstWeekdayLabel => 'हफ़्ता शुरू होता है';

  @override
  String get weightLabel => 'वज़न';

  @override
  String get weightHint => 'वर्कआउट की कैलोरी के अनुमान के लिए';

  @override
  String get weightUnset => 'तय नहीं';

  @override
  String weightValue(String kg) {
    return '$kg kg';
  }

  @override
  String get weightDialogLabel => 'वज़न (kg)';

  @override
  String get clear => 'हटाएँ';

  @override
  String get remindersLabel => 'रिमाइंडर';

  @override
  String get remindersHint => 'हर आदत के रिमाइंडर समय पर एक सूचना';

  @override
  String get remindersBlocked => 'इस ऐप की सूचनाएँ बंद हैं। Android सेटिंग्स में उन्हें चालू करें।';

  @override
  String get allowNotifications => 'अनुमति दें';

  @override
  String get onTimeLabel => 'समय पर रिमाइंडर';

  @override
  String get onTimeHint => 'इसके बिना Android रिमाइंडर एक घंटे तक देर से दिखा सकता है।';

  @override
  String get widgetLabel => 'होम स्क्रीन विजेट';

  @override
  String get widgetHint =>
      'होम स्क्रीन को दबाकर रखें, विजेट चुनें और आदतें जोड़ें, ताकि ऐप खोले बिना आदतें पूरी कर सकें।';

  @override
  String get archivedHabits => 'संग्रह की गई आदतें';

  @override
  String get noArchived => 'संग्रह में कोई आदत नहीं।';

  @override
  String get sampleDataLabel => 'नमूना डेटा लोड करें';

  @override
  String get sampleDataHint => 'आपकी आदतों और वर्कआउट की जगह दस हफ़्तों का नमूना इतिहास रखता है';

  @override
  String get sampleDataConfirm => 'सभी आदतों और वर्कआउट की जगह नमूना डेटा रखें?';

  @override
  String get replace => 'बदलें';

  @override
  String get aboutLabel => 'जानकारी';

  @override
  String get aboutBody => 'Flutter से बना आदत और वर्कआउट ट्रैकर। इसका कोड ओपन सोर्स है।';

  @override
  String get reminderChannelName => 'आदतों के रिमाइंडर';

  @override
  String get reminderChannelDescription => 'हर आदत के रिमाइंडर समय पर याद दिलाना';

  @override
  String get reminderDone => 'पूरा';

  @override
  String get reminderBodyCheck => 'हो जाने पर पूरा पर टैप करें।';

  @override
  String reminderBodyAmount(int target, String unit) {
    return 'आज का लक्ष्य: $target $unit';
  }

  @override
  String reminderBodyMinutes(int target) {
    return 'आज का लक्ष्य: $target मिनट';
  }

  @override
  String get widgetTitle => 'आज';

  @override
  String get widgetEmpty => 'आज कुछ बाकी नहीं';

  @override
  String get widgetStale => 'दिन शुरू करने के लिए आदतें खोलें';

  @override
  String get errorTitle => 'कुछ गलत हो गया';

  @override
  String get retry => 'फिर से कोशिश करें';
}
