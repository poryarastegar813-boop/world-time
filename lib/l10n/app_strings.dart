import 'package:flutter/widgets.dart';

enum AppLanguage { en, fa }

class AppStrings {
  const AppStrings(this.lang);

  final AppLanguage lang;

  bool get isFa => lang == AppLanguage.fa;
  TextDirection get textDirection =>
      isFa ? TextDirection.rtl : TextDirection.ltr;
  String get fontFamily => isFa ? 'Vazirmatn' : 'Inter';

  // App & Onboarding
  String get appTitle => isFa ? 'ساعت جهانی' : 'World Time';
  String get welcomeTitle => isFa ? 'خوش آمدید' : 'Welcome';
  String get welcomeSubtitle => isFa
      ? 'زبان مورد نظر خود را برای شروع انتخاب کنید. هر زمان می‌توانید آن را تغییر دهید.'
      : 'Choose your preferred language to begin. You can switch anytime.';
  String get continueBtn => isFa ? 'شروع' : 'Continue';
  String get languageLabel => isFa ? 'زبان' : 'Language';
  String get englishName => 'English';
  String get persianName => 'فارسی';
  String get darkModeTooltip => isFa ? 'حالت تاریک / روشن' : 'Toggle dark mode';
  String get switchLangTooltip => isFa ? 'تغییر زبان' : 'Switch language';

  // Navigation Tabs
  String get navClock => isFa ? 'ساعت' : 'Clock';
  String get navAlarm => isFa ? 'آلارم' : 'Alarm';
  String get navTimer => isFa ? 'تایمر' : 'Timer';
  String get navSearch => isFa ? 'کاوش' : 'Explore';

  // World Time & Focus Clock
  String get worldTime => isFa ? 'ساعت جهانی' : 'World Time';
  String get listView => isFa ? 'لیست' : 'List view';
  String get mapView => isFa ? 'نقشه' : 'Map view';
  String get sunLabel => isFa ? 'روشنایی' : 'Sun';
  String get resetView => isFa ? 'بازنشانی نما' : 'Reset view';
  String get allCountriesHint => isFa
      ? 'برای دیدن ساعت زنده، هر کشوری را روی نقشه لمس کنید'
      : 'Tap any country to view its live local time';
  String get addCity => isFa ? 'افزودن شهر' : 'Add city';
  String get today => isFa ? 'امروز' : 'Today';
  String get tomorrow => isFa ? 'فردا' : 'Tomorrow';
  String get yesterday => isFa ? 'دیروز' : 'Yesterday';
  String get am => isFa ? 'ق.ظ' : 'AM';
  String get pm => isFa ? 'ب.ظ' : 'PM';
  String get polarDay => isFa ? 'روز ۲۴ ساعته' : '24h Daylight';
  String get polarNight => isFa ? 'شب قطبی' : 'Polar Night';
  String get saveToClock => isFa ? 'ذخیره در لیست' : 'Save';
  String get savedLabel => isFa ? 'ذخیره‌شده' : 'Saved';

  // Explore / Search
  String get exploreCities => isFa ? 'کاوش شهرها' : 'Explore Cities';
  String get searchHint => isFa
      ? 'شهر، کشور یا اختلاف UTC...'
      : 'City, country, or UTC offset...';
  String get noResults => isFa ? 'شهری پیدا نشد' : 'No matching cities found';
  String continentLabel(String key) {
    if (!isFa) return key;
    return switch (key) {
      'All' => 'همه',
      'Americas' => 'آمریکا',
      'Europe' => 'اروپا',
      'Asia' => 'آسیا',
      'Africa' => 'آفریقا',
      'Oceania' => 'اقیانوسیه',
      _ => key,
    };
  }

  // Alarm
  String get alarmsTitle => isFa ? 'آلارم‌ها' : 'Alarms';
  String get newAlarm => isFa ? 'آلارم جدید' : 'New Alarm';
  String get editAlarm => isFa ? 'ویرایش آلارم' : 'Edit Alarm';
  String get alarmLabelHint => isFa ? 'عنوان آلارم (مثلاً بیدارباش)' : 'Alarm label';
  String get defaultAlarmLabel => isFa ? 'آلارم' : 'Alarm';
  String get repeatLabel => isFa ? 'تکرار' : 'Repeat';
  String get onceLabel => isFa ? 'یک‌بار' : 'Once';
  String get everyDayLabel => isFa ? 'هر روز' : 'Every day';
  String get save => isFa ? 'ذخیره' : 'Save';
  String get cancel => isFa ? 'انصراف' : 'Cancel';
  String get delete => isFa ? 'حذف' : 'Delete';
  String get snooze => isFa ? 'چرت ۵ دقیقه' : 'Snooze 5m';
  String get dismiss => isFa ? 'خاموش کردن' : 'Dismiss';
  String get alarmRinging => isFa ? 'زمان آلارم رسیده است' : 'Alarm Ringing';
  String get noAlarms => isFa ? 'هنوز آلارمی تنظیم نشده' : 'No alarms set';
  String get noActiveAlarm => isFa ? 'آلارم فعالی وجود ندارد' : 'All alarms off';
  String get vibrateLabel => isFa ? 'لرزش' : 'Vibrate';

  String nextAlarmIn(Duration d) {
    final days = d.inDays;
    final hours = d.inHours % 24;
    final mins = d.inMinutes % 60;
    if (isFa) {
      if (days > 0) return 'آلارم بعدی تا $days روز و $hours ساعت دیگر';
      if (hours > 0) return 'آلارم بعدی تا $hours ساعت و $mins دقیقه دیگر';
      if (mins > 0) return 'آلارم بعدی تا $mins دقیقه دیگر';
      return 'آلارم بعدی کمتر از یک دقیقه دیگر';
    }
    if (days > 0) return 'Next alarm in ${days}d ${hours}h';
    if (hours > 0) return 'Next alarm in ${hours}h ${mins}m';
    if (mins > 0) return 'Next alarm in ${mins}m';
    return 'Next alarm in < 1m';
  }

  /// Weekday short labels indexed Mon=0 .. Sun=6 (aligned with DateTime.weekday - 1).
  List<String> get weekdayShorts => isFa
      ? const ['د', 'س', 'چ', 'پ', 'ج', 'ش', 'ی']
      : const ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  List<String> get weekdayFullNames => isFa
      ? const [
          'دوشنبه',
          'سه‌شنبه',
          'چهارشنبه',
          'پنج‌شنبه',
          'جمعه',
          'شنبه',
          'یکشنبه',
        ]
      : const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  List<String> get monthNames => isFa
      ? const [
          'ژانویه',
          'فوریه',
          'مارس',
          'آوریل',
          'مه',
          'ژوئن',
          'ژوئیه',
          'اوت',
          'سپتامبر',
          'اکتبر',
          'نوامبر',
          'دسامبر',
        ]
      : const [
          'Jan',
          'Feb',
          'Mar',
          'Apr',
          'May',
          'Jun',
          'Jul',
          'Aug',
          'Sep',
          'Oct',
          'Nov',
          'Dec',
        ];

  String formatDateStacked(DateTime dt) {
    final wd = weekdayFullNames[dt.weekday - 1];
    final mo = monthNames[dt.month - 1];
    return isFa ? '$wd،\n${dt.day} $mo' : '$wd,\n${dt.day} $mo';
  }

  // Timer Modes (Stopwatch, Count-Up, Countdown)
  String get modeStopwatch => isFa ? 'کرنومتر' : 'Stopwatch';
  String get modeCountUp => isFa ? 'تایم‌شمار' : 'Count-Up';
  String get modeCountdown => isFa ? 'معکوس' : 'Countdown';

  String get start => isFa ? 'شروع' : 'Start';
  String get pause => isFa ? 'توقف' : 'Pause';
  String get resume => isFa ? 'ادامه' : 'Resume';
  String get reset => isFa ? 'صفر' : 'Reset';
  String get lap => isFa ? 'دور' : 'Lap';
  String get lapsHeader => isFa ? 'دورهای ثبت‌شده' : 'Laps';
  String get lapPrefix => isFa ? 'دور' : 'Lap';
  String get fastest => isFa ? 'سریع‌ترین' : 'Fastest';
  String get slowest => isFa ? 'کندترین' : 'Slowest';

  // Count-Up / Session Tracker
  String get countUpTitleHint =>
      isFa ? 'نام جلسه (مثلاً مطالعه، ورزش)' : 'Session title (e.g. Focus)';
  String get defaultCountUpTitle => isFa ? 'جلسه تمرکز' : 'Focus Session';
  String get targetOptional => isFa ? 'هدف زمانی' : 'Target Goal';
  String get noTarget => isFa ? 'بدون هدف' : 'No limit';
  String get markCheckpoint => isFa ? 'ثبت نشان' : 'Mark';
  String get checkpointsLabel => isFa ? 'زمان‌های ثبت‌شده' : 'Checkpoints';
  String get goalReached => isFa ? 'به هدف رسیدید!' : 'Goal reached!';

  // Countdown Timer
  String get hoursShort => isFa ? 'ساعت' : 'hr';
  String get minutesShort => isFa ? 'دقیقه' : 'min';
  String get secondsShort => isFa ? 'ثانیه' : 'sec';
  String get presetsLabel => isFa ? 'زمان‌های آماده' : 'Quick presets';
  String get addOneMin => isFa ? '+۱ دقیقه' : '+1m';
  String get endsAtPrefix => isFa ? 'پایان:' : 'Ends at';
  String get timesUp => isFa ? 'زمان به پایان رسید!' : "Time's up!";
  String get restart => isFa ? 'شروع مجدد' : 'Restart';
  String get done => isFa ? 'بستن' : 'Done';
}
