import 'dart:async';
import 'dart:math' as math;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart' hide Text;
import 'package:flutter/material.dart' as m show Text;
import 'package:nutriverse/core/l10n.dart';
import 'package:nutriverse/core/theme_toggle.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:pedometer/pedometer.dart';
import 'package:permission_handler/permission_handler.dart';

import '../core/validators.dart';
import '../data/products.dart';
import '../features/auth/screens/login_screen.dart';
import '../models/models.dart';
import '../services/auth_service.dart';
import '../services/food_estimator.dart';
import '../services/notification_service.dart';
import '../services/profile_service.dart';
import '../state/cart_store.dart';
import '../state/order_store.dart';
import '../state/favorites_store.dart';
import '../core/theme/app_theme.dart';
import '../core/theme/app_colors.dart';
import '../state/shell.dart';
import 'cart_page.dart';

class ProfileHubPage extends StatefulWidget {
  final bool isDarkMode;
  final ValueChanged<bool> onToggleDarkMode;

  const ProfileHubPage({
    super.key,
    required this.isDarkMode,
    required this.onToggleDarkMode,
  });

  @override
  State<ProfileHubPage> createState() => _ProfileHubPageState();
}

class _ProfileHubPageState extends State<ProfileHubPage> {
  final ScrollController _scrollController = ScrollController();

  final List<String> _sections = [
    'Overview',
    'Personal Data',
    'Health',
    'Calories',
    'Habits',
    'Meal Plan',
    'Activity',
  ];
  late final List<GlobalKey> _sectionKeys = List.generate(
    _sections.length,
    (_) => GlobalKey(),
  );

  int _activeSectionIdx = 0;

  // --- Loading ---
  bool _loading = true;
  String? _loadError;

  // --- Real products (loaded live from Firestore `products`) ---
  List<Product> _products = [];
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _productsSub;

  // --- 1 & 2. User Profile & Personal Data State (loaded from the database) ---
  String _fullName = '';
  String _email = '';
  String _phone = '';
  DateTime? _memberSince;
  int _avatarColorIdx = 0;
  final List<Color> _avatarColors = const [
    Color(0xFF396C03),
    Color(0xFF7FA01B),
    Color(0xFFFF8B00),
    Color(0xFFFFD900),
  ];

  String? _gender;
  int? _age;
  double? _heightCm;
  bool _useMetricHeight = true;
  double? _weightKg;
  double? _goalWeightKg;
  bool _useMetricWeight = true;
  String _primaryGoal = 'Maintain';
  String _activityLevel = 'Moderate';
  double _weeklyBudget = 1500;
  String _dietaryPref = 'Standard';
  final List<String> _allergies = [];

  final List<WeightEntry> _weightHistory = [];
  final List<BodyMeasurement> _measurements = [];

  // --- 3. Health Conditions & Indicators State ---
  final List<HealthCondition> _conditions = [];
  final List<Medication> _medications = [];

  final List<HealthIndicator> _indicators = [
    HealthIndicator(
      id: 'blood_pressure',
      name: 'Blood Pressure',
      unit: 'mmHg',
      icon: Icons.favorite,
      color: const Color(0xFFFF8B00),
    ),
    HealthIndicator(
      id: 'blood_sugar',
      name: 'Blood Sugar',
      unit: 'mg/dL',
      icon: Icons.water_drop,
      color: const Color(0xFFFF8B00),
    ),
    HealthIndicator(
      id: 'resting_hr',
      name: 'Resting HR',
      unit: 'bpm',
      icon: Icons.monitor_heart,
      color: const Color(0xFF7FA01B),
    ),
    HealthIndicator(
      id: 'sleep_avg',
      name: 'Sleep Avg',
      unit: 'hrs',
      icon: Icons.bedtime,
      color: const Color(0xFFFFD900),
    ),
  ];

  // --- 4. Calorie & Nutrition Tracker State ---
  int _selectedDayOffset = 0;
  final List<FoodLogItem> _foodLogs = [];

  // One entry per day (key = yyyy-MM-dd): water, sleep, steps, ticks...
  final Map<String, Map<String, dynamic>> _days = {};

  // --- 5. Habit Tracker State ---
  int _waterGoal = 8;
  final Map<String, Map<String, dynamic>> _mealReminders = {
    'Breakfast': {'time': '08:30 AM', 'on': false},
    'Lunch': {'time': '01:30 PM', 'on': false},
    'Dinner': {'time': '07:30 PM', 'on': false},
    'Snack': {'time': '04:30 PM', 'on': false},
  };
  final List<CustomHabit> _customHabits = [];

  // --- 6. Weekly Meal Plan State ---
  int _selectedPlanDayIdx = 0;
  final List<String> _weekDays = weekdayShort;
  PlanMode _globalPlanMode = PlanMode.restaurant;
  late List<PlannedMeal> _dayMeals;

  // --- 7. Activity Plan State ---
  int _stepGoal = 8000;
  int _walkWeekIdx = 0;
  final List<int> _walkPlanTargets = [5000, 7000, 8500, 10000];
  List<bool> _walkDaysChecked = List<bool>.filled(7, false);

  Timer? _walkTimer;
  bool _isWalking = false;
  int _walkSeconds = 0;

  // Ready-made workouts (a catalogue, not user data). Only "completed" is
  // saved per day.
  final List<WorkoutItem> _workouts = [
    WorkoutItem(
      id: 'mobility_core',
      name: 'Morning Mobility & Core',
      durationMin: 15,
      level: 'Beginner',
      calories: 110,
      equipmentFree: true,
      exercises: [
        'Cat-Cow Stretch (60s)',
        'Dead Bug (3x12)',
        'Glute Bridges (3x15)',
        'Forearm Plank (3x30s)',
      ],
    ),
    WorkoutItem(
      id: 'hiit_full_body',
      name: 'Full-Body Fat Burn HIIT',
      durationMin: 25,
      level: 'Intermediate',
      calories: 245,
      equipmentFree: true,
      exercises: [
        'Jumping Jacks (45s)',
        'Bodyweight Squats (3x15)',
        'Incline Push-ups (3x12)',
        'Mountain Climbers (3x30s)',
        'Reverse Lunges (3x12)',
      ],
    ),
    WorkoutItem(
      id: 'evening_yoga',
      name: 'Evening Stress-Relief Yoga',
      durationMin: 20,
      level: 'All Levels',
      calories: 85,
      equipmentFree: true,
      exercises: [
        'Child\'s Pose (90s)',
        'Downward Dog (60s)',
        'Seated Forward Fold (60s)',
        'Supine Twist (60s/side)',
      ],
    ),
  ];

  // --- Real step counter (phone sensor) ---
  StreamSubscription<StepCount>? _pedoSub;
  String _pedoStatus = 'starting'; // starting | on | denied | unavailable
  DateTime _lastPedoSave = DateTime.fromMillisecondsSinceEpoch(0);
  bool _pedoDirty = false;

  // --- 8. Settings State ---
  bool _notificationsEnabled = true;
  Timer? _dayWatch;
  String _loadedDayKey = '';

  // ==========================================================================
  // TODAY'S NUMBERS (read from the `days` map, written with _updateToday)
  // ==========================================================================
  DateTime _daysAgo(int n) {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day - n);
  }

  String get _todayKey => dayKey(DateTime.now());
  Map<String, dynamic> get _today =>
      _days[_todayKey] ?? const <String, dynamic>{};

  int get _waterGlasses => (_today['water'] as num?)?.toInt() ?? 0;
  double? get _lastSleepHours => (_today['sleepHours'] as num?)?.toDouble();
  // Steps typed in by hand (or from the walk timer) + steps from the sensor.
  int get _manualSteps => (_today['steps'] as num?)?.toInt() ?? 0;
  int get _todaySteps => _stepsOf(_today);
  static int _stepsOf(Map<String, dynamic> d) =>
      ((d['steps'] as num?)?.toInt() ?? 0) +
      ((d['pedoSteps'] as num?)?.toInt() ?? 0);
  int get _burnedCalories => (_today['burned'] as num?)?.toInt() ?? 0;
  int get _activeMinutes => (_today['activeMin'] as num?)?.toInt() ?? 0;

  List<String> _todayList(String field) =>
      List<String>.from((_today[field] as List?) ?? const []);

  /// Changes today's numbers on screen right away and saves them.
  void _updateToday(Map<String, dynamic> patch) {
    final key = _todayKey;
    setState(() => _days[key] = {...(_days[key] ?? {}), ...patch, 'key': key});
    _save(() => ProfileService.instance.saveDay(key, patch));
  }

  /// Runs a database write in the background. The screen already shows the
  /// change, so a failure only needs a message.
  void _save(Future<void> Function() op) {
    op().catchError((Object e) {
      debugPrint('Save failed: $e');
      if (mounted) {
        _showToast('Could not save. Check your connection.', isError: true);
      }
    });
  }

  void _saveSetting(Map<String, dynamic> data) =>
      _save(() => ProfileService.instance.saveProfile(data));

  // ==========================================================================
  // REAL PRODUCTS FROM FIRESTORE
  // ==========================================================================
  void _listenProducts() {
    _productsSub = FirebaseFirestore.instance
        .collection('products')
        .snapshots()
        .listen((snap) {
          final list = <Product>[];
          for (final doc in snap.docs) {
            final data = doc.data();
            if (data['isAvailable'] == false) continue;
            try {
              list.add(Product.fromMap(doc.id, data));
            } catch (e) {
              debugPrint('Bad product ${doc.id}: $e');
            }
          }
          if (!mounted) return;
          setState(() {
            _products = list;
            _dayMeals = _buildMealsForMode(_globalPlanMode);
          });
        }, onError: (Object e) => debugPrint('Products stream failed: $e'));
  }

  @override
  void initState() {
    super.initState();
    _dayMeals = _buildMealsForMode(_globalPlanMode);
    _scrollController.addListener(_onScroll);
    _dayWatch = Timer.periodic(
      const Duration(minutes: 1),
      (_) => _checkNewDay(),
    );
    _listenProducts();
    _loadAll();
  }

  @override
  void dispose() {
    _walkTimer?.cancel();
    _dayWatch?.cancel();
    _productsSub?.cancel();
    _scrollController.dispose();
    _pedoSub?.cancel();
    try {
      final svc = ProfileService.instance;
      if (_pedoDirty) {
        final d = _days[_todayKey];
        if (d != null) {
          svc
              .saveDay(_todayKey, {
                'stepBase': d['stepBase'],
                'stepOffset': d['stepOffset'],
                'lastCounter': d['lastCounter'],
                'pedoSteps': d['pedoSteps'],
              })
              .catchError((Object _) {});
        }
      }
      // A walk that was still running is saved, not lost.
      if (_walkSeconds > 0) {
        final kcal = (_walkSeconds * 0.08).round().clamp(1, 500);
        svc
            .saveDay(_todayKey, {
              'burned': _burnedCalories + kcal,
              'activeMin': _activeMinutes + (_walkSeconds / 60).ceil(),
            })
            .catchError((Object _) {});
      }
    } catch (_) {
      // Signed out already: nothing to save.
    }
    super.dispose();
  }

  void _onScroll() {
    for (int i = _sectionKeys.length - 1; i >= 0; i--) {
      final ctx = _sectionKeys[i].currentContext;
      if (ctx != null) {
        final box = ctx.findRenderObject() as RenderBox;
        final pos = box.localToGlobal(Offset.zero).dy;
        if (pos <= 180) {
          if (_activeSectionIdx != i) {
            setState(() => _activeSectionIdx = i);
          }
          break;
        }
      }
    }
  }

  void _scrollToSection(int index) {
    setState(() => _activeSectionIdx = index);
    final ctx = _sectionKeys[index].currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeOutCubic,
        alignment: 0.02,
      );
    }
  }

  // ==========================================================================
  // LIVE HEALTH CALCULATIONS
  // ==========================================================================
  bool get _hasBody =>
      _gender != null && _age != null && _heightCm != null && _weightKg != null;

  double? get _bmi {
    final h = _heightCm, w = _weightKg;
    if (h == null || w == null) return null;
    final hMeters = h / 100.0;
    return w / (hMeters * hMeters);
  }

  String get _bmiCategory {
    final b = _bmi;
    if (b == null) return '';
    if (b < 18.5) return 'Underweight';
    if (b < 25) return 'Healthy';
    if (b < 30) return 'Overweight';
    return 'Obese';
  }

  double? get _bmr {
    if (!_hasBody) return null;
    final base = (10 * _weightKg!) + (6.25 * _heightCm!) - (5 * _age!);
    return _gender == 'Male' ? base + 5 : base - 161;
  }

  int? get _dailyCalorieTarget {
    final bmr = _bmr;
    if (bmr == null) return null;
    const multipliers = {
      'Sedentary': 1.2,
      'Light': 1.375,
      'Moderate': 1.55,
      'Active': 1.725,
      'Very active': 1.9,
    };
    double tdee = bmr * (multipliers[_activityLevel] ?? 1.55);
    if (_primaryGoal == 'Lose weight') tdee -= 400;
    if (_primaryGoal == 'Gain muscle') tdee += 300;
    return tdee.round().clamp(1200, 4000);
  }

  // Food eaten today (profile header, activity, meal plan).
  List<FoodLogItem> get _todayLogs =>
      _foodLogs.where((f) => f.dateKey == _todayKey).toList();
  int get _consumedCalories => _todayLogs.fold(0, (s, e) => s + e.kcal);

  // Food eaten on the day picked in the Calories section.
  String get _selectedDayKey => dayKey(_daysAgo(-_selectedDayOffset));
  List<FoodLogItem> get _selectedLogs =>
      _foodLogs.where((f) => f.dateKey == _selectedDayKey).toList();
  int get _selCalories => _selectedLogs.fold(0, (s, e) => s + e.kcal);
  int get _selProtein => _selectedLogs.fold(0, (s, e) => s + e.protein);
  int get _selCarbs => _selectedLogs.fold(0, (s, e) => s + e.carbs);
  int get _selFats => _selectedLogs.fold(0, (s, e) => s + e.fats);

  int? get _targetProtein {
    final t = _dailyCalorieTarget;
    return t == null ? null : ((t * 0.30) / 4).round();
  }

  int? get _targetCarbs {
    final t = _dailyCalorieTarget;
    return t == null ? null : ((t * 0.40) / 4).round();
  }

  int? get _targetFats {
    final t = _dailyCalorieTarget;
    return t == null ? null : ((t * 0.30) / 9).round();
  }

  // ---- Charts and streak, worked out from what was really logged ----
  List<DateTime> _lastSevenDays() => List.generate(7, (i) => _daysAgo(6 - i));

  List<String> _lastSevenLabels() =>
      _lastSevenDays().map((d) => weekdayShort[d.weekday - 1]).toList();

  List<int> _weeklyCalorieValues() => _lastSevenDays().map((d) {
    final k = dayKey(d);
    return _foodLogs.where((f) => f.dateKey == k).fold(0, (s, e) => s + e.kcal);
  }).toList();

  List<int> _weeklyStepValues() => _lastSevenDays()
      .map((d) => _stepsOf(_days[dayKey(d)] ?? const <String, dynamic>{}))
      .toList();

  /// 0 = nothing logged that day, up to 3 = a lot logged.
  int _dayLevel(String key) {
    final d = _days[key] ?? const <String, dynamic>{};
    var n = 0;
    if (_foodLogs.any((f) => f.dateKey == key)) n++;
    if (((d['water'] as num?) ?? 0) > 0) n++;
    if (_stepsOf(d) > 0) n++;
    if (d['sleepHours'] != null) n++;
    if (((d['medsTaken'] as List?) ?? const []).isNotEmpty) n++;
    if (((d['habitsDone'] as List?) ?? const []).isNotEmpty) n++;
    if (((d['workoutsDone'] as List?) ?? const []).isNotEmpty) n++;
    return n.clamp(0, 3);
  }

  List<int> _heatmapLevels() =>
      List.generate(14, (i) => _dayLevel(dayKey(_daysAgo(13 - i))));

  int get _streakDays {
    var n = 0;
    var back = _dayLevel(_todayKey) > 0 ? 0 : 1; // today may still be empty
    while (n < 60 && _dayLevel(dayKey(_daysAgo(back))) > 0) {
      n++;
      back++;
    }
    return n;
  }

  String _formatWeight(double kg) {
    if (_useMetricWeight) return '${kg.toStringAsFixed(1)} kg';
    return '${(kg * 2.20462).toStringAsFixed(1)} lb';
  }

  String _formatHeight(double cm) {
    if (_useMetricHeight) return '${cm.round()} cm';
    final totalInches = cm / 2.54;
    final feet = totalInches ~/ 12;
    final inches = (totalInches % 12).round();
    return '$feet\' $inches"';
  }

  // ==========================================================================
  // DATABASE: LOAD, LOG OUT, AND SMALL WRITES
  // ==========================================================================
  DateTime _ts(Object? v) => v is Timestamp ? v.toDate() : DateTime.now();

  // ==========================================================================
  // STEP SENSOR + REMINDERS
  // ==========================================================================
  bool get _isPhone =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  Future<void> _startPedometer() async {
    if (!_isPhone) {
      if (mounted) setState(() => _pedoStatus = 'unavailable');
      return;
    }
    try {
      var status = await Permission.activityRecognition.status;
      if (!status.isGranted) {
        status = await Permission.activityRecognition.request();
      }
      if (!status.isGranted) {
        if (mounted) setState(() => _pedoStatus = 'denied');
        return;
      }
      await _pedoSub?.cancel();
      _pedoSub = Pedometer.stepCountStream.listen(
        _onStepCount,
        onError: (Object e) {
          debugPrint('Step sensor error: $e');
          if (mounted) setState(() => _pedoStatus = 'unavailable');
        },
      );
      if (mounted) setState(() => _pedoStatus = 'on');
    } catch (e) {
      debugPrint('Could not start step counter: $e');
      if (mounted) setState(() => _pedoStatus = 'unavailable');
    }
  }

  Future<void> _enableStepCounting() async {
    final st = await Permission.activityRecognition.status;
    if (st.isPermanentlyDenied) {
      await openAppSettings();
      return;
    }
    await _startPedometer();
  }

  /// The phone's counter is "steps since the phone last restarted", so
  /// today's steps = counter now minus the counter at the start of today.
  void _onStepCount(StepCount event) {
    if (!mounted) return;
    final counter = event.steps;
    final key = _todayKey;
    final day = Map<String, dynamic>.from(
      _days[key] ?? const <String, dynamic>{},
    );
    final isFirstReadingToday = day['stepBase'] == null;
    var base = (day['stepBase'] as num?)?.toInt();
    var offset = (day['stepOffset'] as num?)?.toInt() ?? 0;
    if (base == null) {
      // First reading of the day: start counting from here.
      base = counter;
    } else if (counter < base) {
      // The phone restarted, so its counter started again from zero.
      offset = (day['pedoSteps'] as num?)?.toInt() ?? 0;
      base = 0;
    }
    final pedo = offset + (counter - base);
    if (!isFirstReadingToday && pedo == (day['pedoSteps'] as num?)?.toInt()) {
      return;
    }

    final patch = <String, dynamic>{
      'stepBase': base,
      'stepOffset': offset,
      'lastCounter': counter,
      'pedoSteps': pedo,
    };
    setState(() => _days[key] = {...day, ...patch, 'key': key});
    _pedoDirty = true;
    final now = DateTime.now();
    if (isFirstReadingToday ||
        now.difference(_lastPedoSave) >= const Duration(seconds: 20)) {
      _lastPedoSave = now;
      _pedoDirty = false;
      _save(() => ProfileService.instance.saveDay(key, patch));
    }
  }

  /// Rebuilds every phone reminder from what is on screen.
  /// [ask] = true when the user just turned something on, so we may need to
  /// ask for the notification permission.
  Future<void> _syncReminders({bool ask = false}) async {
    final items = <ReminderItem>[];
    if (_notificationsEnabled) {
      var id = 100;
      for (final e in _mealReminders.entries) {
        final t = parseClockTime((e.value['time'] as String?) ?? '');
        if (e.value['on'] == true && t != null) {
          items.add(
            ReminderItem(
              id: id,
              title: '${e.key} time',
              body: 'Time to eat. Log it in NutriVerse.',
              hour: t.hour,
              minute: t.minute,
            ),
          );
        }
        id++;
      }
      for (var i = 0; i < _medications.length; i++) {
        final m = _medications[i];
        final t = parseClockTime(m.time);
        if (!m.reminderOn || t == null) continue;
        items.add(
          ReminderItem(
            id: 1000 + i,
            title: 'Take ${m.name}',
            body: m.dose,
            hour: t.hour,
            minute: t.minute,
          ),
        );
      }
      for (var i = 0; i < _customHabits.length; i++) {
        final h = _customHabits[i];
        final t = parseClockTime(h.time);
        if (!h.reminderOn || t == null) continue;
        items.add(
          ReminderItem(
            id: 2000 + i,
            title: h.name,
            body: h.target.isEmpty
                ? 'Time for your habit.'
                : 'Your daily target: ${h.target}',
            hour: t.hour,
            minute: t.minute,
          ),
        );
      }
    }
    try {
      if (ask && items.isNotEmpty && _isPhone) {
        final ok = await NotificationService.instance.requestPermission();
        if (!ok && mounted) {
          _showToast(
            'Allow notifications in your phone settings to get reminders',
            isError: true,
          );
        }
      }
      await NotificationService.instance.schedule(items);
    } catch (e) {
      debugPrint('Could not schedule reminders: $e');
    }
  }

  Future<void> _pickMealTime(String meal) async {
    final cur = parseClockTime(
      (_mealReminders[meal]!['time'] as String?) ?? '',
    );
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: cur?.hour ?? 8, minute: cur?.minute ?? 0),
    );
    if (picked == null || !mounted) return;
    setState(
      () => _mealReminders[meal]!['time'] = formatClockTime(
        picked.hour,
        picked.minute,
      ),
    );
    _saveSetting({'mealReminders': _mealReminders});
    _syncReminders(ask: _mealReminders[meal]!['on'] == true);
  }

  void _retryLoad() {
    setState(() {
      _loading = true;
      _loadError = null;
    });
    _loadAll();
  }

  /// If the app stays open past midnight, load the new day.
  void _checkNewDay() {
    if (!mounted || _loading || _loadedDayKey == _todayKey) return;
    _selectedDayOffset = 0;
    _loadAll();
  }

  /// "yyyy-MM-dd" of this week's Monday.
  String _mondayKey() {
    final n = DateTime.now();
    return dayKey(DateTime(n.year, n.month, n.day - (n.weekday - 1)));
  }

  Future<void> _loadAll() async {
    _loadedDayKey = _todayKey;
    try {
      final svc = ProfileService.instance;
      final since = dayKey(_daysAgo(59));
      final r = await Future.wait<Object>([
        svc.getProfile(),
        svc.list('weights', orderBy: 'at'),
        svc.list('measurements', orderBy: 'at', descending: true),
        svc.list('conditions', orderBy: 'createdAt'),
        svc.list('medications', orderBy: 'createdAt'),
        svc.list('indicators'),
        svc.listSince('foodLogs', 'dateKey', since),
        svc.list('habits', orderBy: 'createdAt'),
        svc.listSince('days', 'key', since),
      ]).timeout(const Duration(seconds: 20));

      List<QueryDocumentSnapshot<Map<String, dynamic>>> docs(int i) =>
          r[i] as List<QueryDocumentSnapshot<Map<String, dynamic>>>;
      final p = r[0] as Map<String, dynamic>;
      favorites.load();
      final user = FirebaseAuth.instance.currentUser;

      // ---- account + personal data
      _email = user?.email ?? (p['email'] as String? ?? '');
      final savedName = (p['fullName'] as String?)?.trim() ?? '';
      final authName = user?.displayName?.trim() ?? '';
      _fullName = savedName.isNotEmpty
          ? savedName
          : (authName.isNotEmpty ? authName : _email.split('@').first);
      _phone = (p['phone'] as String?) ?? '';
      _memberSince =
          user?.metadata.creationTime ??
          (p['createdAt'] is Timestamp
              ? (p['createdAt'] as Timestamp).toDate()
              : null);
      _avatarColorIdx =
          ((p['avatarColorIdx'] as num?)?.toInt() ?? 0) % _avatarColors.length;
      _gender = p['gender'] as String?;
      _age = (p['age'] as num?)?.toInt();
      _heightCm = (p['heightCm'] as num?)?.toDouble();
      _weightKg = (p['weightKg'] as num?)?.toDouble();
      _goalWeightKg = (p['goalWeightKg'] as num?)?.toDouble();
      _primaryGoal = (p['primaryGoal'] as String?) ?? _primaryGoal;
      _activityLevel = (p['activityLevel'] as String?) ?? _activityLevel;
      _dietaryPref = (p['dietaryPref'] as String?) ?? _dietaryPref;
      _weeklyBudget = (p['weeklyBudget'] as num?)?.toDouble() ?? _weeklyBudget;
      _stepGoal = (p['stepGoal'] as num?)?.toInt() ?? _stepGoal;
      _waterGoal = (p['waterGoal'] as num?)?.toInt() ?? _waterGoal;
      _useMetricWeight = (p['useMetric'] as bool?) ?? true;
      _useMetricHeight = _useMetricWeight;
      _notificationsEnabled = (p['notificationsEnabled'] as bool?) ?? true;
      _walkWeekIdx = ((p['walkWeekIdx'] as num?)?.toInt() ?? 0).clamp(0, 3);
      final walk = p['walkDays'];
      if (walk is List &&
          walk.length == 7 &&
          p['walkWeekStart'] == _mondayKey()) {
        _walkDaysChecked = walk.map((e) => e == true).toList();
      } else {
        // A new week starts with an empty plan.
        _walkDaysChecked = List<bool>.filled(7, false);
        if (walk is List && walk.any((e) => e == true)) {
          _saveSetting({
            'walkDays': _walkDaysChecked,
            'walkWeekStart': _mondayKey(),
          });
        }
      }
      _allergies
        ..clear()
        ..addAll(List<String>.from((p['allergies'] as List?) ?? const []));
      final reminders = p['mealReminders'];
      if (reminders is Map) {
        for (final k in _mealReminders.keys) {
          final v = reminders[k];
          if (v is Map) {
            _mealReminders[k] = {
              'time': (v['time'] as String?) ?? _mealReminders[k]!['time'],
              'on': v['on'] == true,
            };
          }
        }
      }
      if (p['darkMode'] is bool) {
        appThemeMode.value = (p['darkMode'] as bool)
            ? ThemeMode.dark
            : ThemeMode.light;
      }
      if (p['language'] is String) {
        appLocale.value = localeFromCode(p['language'] as String);
      }

      // ---- days (water, steps, sleep, ticks)
      _days.clear();
      for (final d in docs(8)) {
        _days[d.id] = d.data();
      }
      final medsTaken = _todayList('medsTaken');
      final habitsDone = _todayList('habitsDone');
      final workoutsDone = _todayList('workoutsDone');

      // ---- lists
      _weightHistory
        ..clear()
        ..addAll(
          docs(1).map(
            (d) => WeightEntry(
              id: d.id,
              at: _ts(d['at']),
              kg: (d['kg'] as num).toDouble(),
            ),
          ),
        );
      _measurements
        ..clear()
        ..addAll(
          docs(2).map(
            (d) => BodyMeasurement(
              id: d.id,
              at: _ts(d['at']),
              waist: (d['waist'] as num).toDouble(),
              chest: (d['chest'] as num).toDouble(),
              hips: (d['hips'] as num).toDouble(),
              bodyFat: (d['bodyFat'] as num).toDouble(),
            ),
          ),
        );
      _conditions
        ..clear()
        ..addAll(
          docs(3).map(
            (d) => HealthCondition(
              id: d.id,
              name: (d['name'] as String?) ?? '',
              since: (d['since'] as String?) ?? '',
              notes: (d['notes'] as String?) ?? '',
              nutritionTip: (d['nutritionTip'] as String?) ?? '',
            ),
          ),
        );
      _medications
        ..clear()
        ..addAll(
          docs(4).map(
            (d) => Medication(
              id: d.id,
              name: (d['name'] as String?) ?? '',
              dose: (d['dose'] as String?) ?? '',
              time: (d['time'] as String?) ?? '',
              reminderOn: d['reminderOn'] != false,
              takenToday: medsTaken.contains(d.id),
            ),
          ),
        );
      for (final ind in _indicators) {
        ind.latestValue = '';
        ind.history.clear();
      }
      for (final d in docs(5)) {
        final matches = _indicators.where((i) => i.id == d.id);
        if (matches.isEmpty) continue;
        final ind = matches.first;
        ind.latestValue = (d['latestValue'] as String?) ?? '';
        ind.history.addAll(
          ((d['history'] as List?) ?? const []).map(
            (e) => (e as num).toDouble(),
          ),
        );
      }
      _foodLogs
        ..clear()
        ..addAll(
          docs(6).map(
            (d) => FoodLogItem(
              id: d.id,
              dateKey: (d['dateKey'] as String?) ?? '',
              name: (d['name'] as String?) ?? '',
              mealType: (d['mealType'] as String?) ?? 'Snacks',
              kcal: (d['kcal'] as num?)?.toInt() ?? 0,
              protein: (d['protein'] as num?)?.toInt() ?? 0,
              carbs: (d['carbs'] as num?)?.toInt() ?? 0,
              fats: (d['fats'] as num?)?.toInt() ?? 0,
            ),
          ),
        );
      _customHabits
        ..clear()
        ..addAll(
          docs(7).map(
            (d) => CustomHabit(
              id: d.id,
              name: (d['name'] as String?) ?? '',
              icon: Icons.star_outline,
              target: (d['target'] as String?) ?? '',
              time: (d['time'] as String?) ?? '',
              reminderOn: d['reminderOn'] != false,
              completedToday: habitsDone.contains(d.id),
            ),
          ),
        );
      for (final w in _workouts) {
        w.completed = workoutsDone.contains(w.id);
      }

      if (!mounted) return;
      setState(() {
        _dayMeals = _buildMealsForMode(_globalPlanMode);
        _loading = false;
      });
      _syncReminders();
      _startPedometer();
    } catch (e) {
      debugPrint('Loading profile failed: $e');
      if (!mounted) return;
      setState(() {
        _loading = false;
        final detail = e is FirebaseException
            ? e.code
            : e.runtimeType.toString();
        _loadError =
            'We could not load your profile ($detail). Check your connection and try again.';
      });
    }
  }

  Future<void> _logout() async {
    final ok = await _confirmDestructive(
      'Log Out?',
      'Are you sure you want to log out of NutriVerse?',
    );
    if (!ok || !mounted) return;
    try {
      await AuthService.instance.signOut();
    } catch (e) {
      if (mounted) {
        _showToast('Could not log out. Please try again.', isError: true);
      }
      return;
    }
    // Nothing from this account should be left for the next person.
    NotificationService.instance.cancelAll().catchError((Object _) {});
    cart.clear();
    favorites.clearLocal();
    orderStore.clear();
    tabIndex.value = 0;
    coachContext = '';
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  void _saveProfileFields() {
    _saveSetting({
      'fullName': _fullName,
      'phone': _phone,
      'gender': _gender,
      'age': _age,
      'heightCm': _heightCm,
      'weightKg': _weightKg,
      'goalWeightKg': _goalWeightKg,
      'primaryGoal': _primaryGoal,
      'activityLevel': _activityLevel,
      'dietaryPref': _dietaryPref,
      'weeklyBudget': _weeklyBudget,
      'stepGoal': _stepGoal,
      'waterGoal': _waterGoal,
    });
  }

  void _setDark(bool dark) {
    widget.onToggleDarkMode(dark);
    _saveSetting({'darkMode': dark});
  }

  /// Adds a weight entry. Call inside setState.
  void _addWeightEntry(double kg) {
    final ref = ProfileService.instance.newDoc('weights');
    final now = DateTime.now();
    _weightHistory.add(WeightEntry(id: ref.id, at: now, kg: kg));
    _save(
      () => ProfileService.instance.set(ref, {
        'at': Timestamp.fromDate(now),
        'kg': kg,
      }),
    );
  }

  void _addFoodLog({
    required String name,
    required String mealType,
    required int kcal,
    required int protein,
    required int carbs,
    required int fats,
    required String dateKey,
  }) {
    final ref = ProfileService.instance.newDoc('foodLogs');
    setState(
      () => _foodLogs.add(
        FoodLogItem(
          id: ref.id,
          dateKey: dateKey,
          name: name,
          mealType: mealType,
          kcal: kcal,
          protein: protein,
          carbs: carbs,
          fats: fats,
        ),
      ),
    );
    _save(
      () => ProfileService.instance.set(ref, {
        'dateKey': dateKey,
        'name': name,
        'mealType': mealType,
        'kcal': kcal,
        'protein': protein,
        'carbs': carbs,
        'fats': fats,
        'createdAt': Timestamp.now(),
      }),
    );
  }

  /// A planned meal counts as eaten when it is in today's food log.
  bool _isEaten(PlannedMeal m) {
    final type = m.slot == 'Snack' ? 'Snacks' : m.slot;
    return _todayLogs.any((f) => f.name == m.title && f.mealType == type);
  }

  Future<void> _deleteWeight(WeightEntry e) async {
    if (!await _confirmDestructive(
      'Delete weight entry?',
      '${e.date} • ${_formatWeight(e.kg)}',
    )) {
      return;
    }
    final wasLatest =
        _weightHistory.isNotEmpty && identical(e, _weightHistory.last);
    setState(() {
      _weightHistory.remove(e);
      if (wasLatest && _weightHistory.isNotEmpty) {
        _weightKg = _weightHistory.last.kg;
      }
    });
    _save(() => ProfileService.instance.delete('weights', e.id));
    if (wasLatest && _weightHistory.isNotEmpty) {
      _saveSetting({'weightKg': _weightKg});
    }
    _showToast('Weight entry deleted');
  }

  Future<void> _deleteMeasurement(BodyMeasurement m) async {
    if (!await _confirmDestructive(
      'Delete measurements?',
      'Remove the entry from ${m.date}?',
    )) {
      return;
    }
    setState(() => _measurements.remove(m));
    _save(() => ProfileService.instance.delete('measurements', m.id));
    _showToast('Measurements deleted');
  }

  void _removeFood(FoodLogItem item) {
    setState(() => _foodLogs.remove(item));
    _save(() => ProfileService.instance.delete('foodLogs', item.id));
  }

  void _setMedTaken(Medication m, bool taken) {
    m.takenToday = taken;
    _updateToday({
      'medsTaken': _medications
          .where((x) => x.takenToday)
          .map((x) => x.id)
          .toList(),
    });
    if (taken) _showToast('${m.name} marked as taken!');
  }

  void _setMedReminder(Medication m, bool on) {
    setState(() => m.reminderOn = on);
    _save(
      () => ProfileService.instance.update('medications', m.id, {
        'reminderOn': on,
      }),
    );
    _syncReminders(ask: on);
  }

  void _setMealReminder(String meal, bool on) {
    setState(() => _mealReminders[meal]!['on'] = on);
    _saveSetting({'mealReminders': _mealReminders});
    _syncReminders(ask: on);
  }

  void _toggleHabit(CustomHabit h) {
    h.completedToday = !h.completedToday;
    _updateToday({
      'habitsDone': _customHabits
          .where((x) => x.completedToday)
          .map((x) => x.id)
          .toList(),
    });
  }

  Future<void> _deleteHabit(CustomHabit h) async {
    if (!await _confirmDestructive('Delete Habit?', 'Remove "${h.name}"?')) {
      return;
    }
    setState(() => _customHabits.remove(h));
    _save(() => ProfileService.instance.delete('habits', h.id));
    _syncReminders();
    _showToast('Habit removed');
  }

  void _removeAllergy(String a) {
    setState(() {
      _allergies.remove(a);
      _dayMeals = _buildMealsForMode(_globalPlanMode);
    });
    _saveSetting({'allergies': _allergies});
  }

  void _openAddAllergyDialog() {
    final ctrl = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Allergy or Dislike'),
        content: TextField(
          controller: ctrl,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            labelText: 'e.g. Peanuts',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final v = ctrl.text.trim();
              if (v.isEmpty) return;
              if (!_allergies.any((a) => a.toLowerCase() == v.toLowerCase())) {
                setState(() {
                  _allergies.add(v);
                  _dayMeals = _buildMealsForMode(_globalPlanMode);
                });
                _saveSetting({'allergies': _allergies});
              }
              Navigator.pop(ctx);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  String _doctorSummary() {
    final bmi = _bmi;
    final target = _dailyCalorieTarget;
    return 'Patient: $_fullName (${_age == null ? "age not set" : "$_age yrs"}${_gender == null ? "" : ", $_gender"})\n'
        'Weight: ${_weightKg == null ? "not set" : "${_weightKg!.toStringAsFixed(1)} kg"} | BMI: ${bmi == null ? "n/a" : "${bmi.toStringAsFixed(1)} ($_bmiCategory)"}\n'
        'Conditions: ${_conditions.isEmpty ? "None recorded" : _conditions.map((e) => e.name).join(", ")}\n'
        'Allergies: ${_allergies.isEmpty ? "None recorded" : _allergies.join(", ")}\n'
        'Medications: ${_medications.isEmpty ? "None recorded" : _medications.map((m) => "${m.name} ${m.dose}").join(", ")}\n'
        'Steps today: $_todaySteps | Target: ${target == null ? "n/a" : "$target kcal/day"}';
  }

  void _showToast(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isError ? Icons.error_outline : Icons.check_circle_outline,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(child: Text(msg)),
          ],
        ),
        behavior: SnackBarBehavior.floating,
        backgroundColor: isError
            ? const Color(0xFFDC2626)
            : const Color(0xFF264A02),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<bool> _confirmDestructive(String title, String body) async {
    final res = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
    return res ?? false;
  }

  // ==========================================================================
  // MEAL PLAN GENERATOR (built from REAL products loaded from Firestore)
  // ==========================================================================
  /// The weekly plan is built from the products in Firestore, so every meal
  /// has its photo, its macros and can be added to the cart. Products that
  /// contain one of the user's allergies are skipped. The four plan modes pick
  /// different products and show them differently.
  List<PlannedMeal> _buildMealsForMode(PlanMode mode) {
    bool safe(Product p) {
      final text = '${p.name} ${p.ingredients.join(' ')} ${p.tags.join(' ')}'
          .toLowerCase();
      return !_allergies.any((a) => text.contains(a.toLowerCase()));
    }

    List<Product> inCategory(String id) =>
        _products.where((p) => p.categoryId == id && safe(p)).toList();

    final meals = inCategory('healthy_meals');
    final snacks = inCategory('healthy_snacks');
    final drinks = inCategory('smoothies_juices');

    // Each mode starts at a different place in the lists, and each day moves on,
    // so the modes and the days do not repeat the same food.
    final shift = mode.index * 2 + _selectedPlanDayIdx;

    Product? pick(List<Product> l, int i) => l.isEmpty ? null : l[i % l.length];

    // "NutriVerse Market": ready-to-grab items that our own store sells
    // (wraps, sandwiches, salads, snacks and drinks), not the cooked bowls.
    final grabMeals = meals
        .where(
          (p) => RegExp(
            'Wrap|Sandwich|Salad',
            caseSensitive: false,
          ).hasMatch(p.name),
        )
        .toList();

    String subtitleFor(Product p) {
      final items = p.ingredients.isEmpty ? '' : p.ingredients.join(', ');
      if (mode == PlanMode.cookOwn && items.isNotEmpty) {
        return 'Cook with: $items';
      }
      return p.description;
    }

    PlannedMeal? from(String slot, Product? p) => p == null
        ? null
        : PlannedMeal(
            slot: slot,
            mode: mode,
            title: p.name,
            subtitle: subtitleFor(p),
            kcal: p.calories,
            protein: p.protein,
            carbs: p.carbs,
            fats: p.fats,
            price: p.price,
            productId: p.id,
            imageUrl: p.imageUrl.isEmpty ? null : p.imageUrl,
          );

    final useGrab = mode == PlanMode.supermarket && grabMeals.isNotEmpty;
    final lunchDinner = useGrab ? grabMeals : meals;

    return <PlannedMeal?>[
      from(
        'Breakfast',
        useGrab ? pick(snacks, shift + 2) : pick(drinks, shift),
      ),
      from('Lunch', pick(lunchDinner, shift)),
      from('Dinner', pick(lunchDinner, useGrab ? shift + 1 : shift + 3)),
      from('Snack', useGrab ? pick(drinks, shift) : pick(snacks, shift)),
    ].whereType<PlannedMeal>().toList();
  }

  // Sent to the diet coach with each question. No name or email.
  String get _coachContext =>
      'Allergies: ${_allergies.join(', ')}. '
      'Health conditions: ${_conditions.map((c) => c.name).join(', ')}. '
      'Medications and supplements: ${_medications.map((m) => m.name).join(', ')}. '
      'Diet preference: $_dietaryPref. Goal: $_primaryGoal. '
      'Activity level: $_activityLevel.';

  // ==========================================================================
  // BUILD
  // ==========================================================================
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = widget.isDarkMode;

    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_loadError != null) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.cloud_off_outlined, size: 48),
                const SizedBox(height: 12),
                Text(_loadError!, textAlign: TextAlign.center),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: _retryLoad,
                  child: const Text('Try again'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    coachContext = _coachContext;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        surfaceTintColor: Colors.transparent,
        titleSpacing: 16,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [cs.primary, const Color(0xFF396C03)],
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.eco, color: Colors.white, size: 18),
            ),
            const SizedBox(width: 10),
            const Text(
              'NutriVerse',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 19),
            ),
          ],
        ),
        actions: [
          ThemeToggleButton(),
          ListenableBuilder(
            listenable: cart,
            builder: (_, __) => IconButton(
              tooltip: 'Cart',
              onPressed: _openCart,
              icon: Badge(
                isLabelVisible: cart.count > 0,
                label: Text('${cart.count}'),
                backgroundColor: Citrus.tangerine,
                child: const Icon(Icons.shopping_bag_outlined),
              ),
            ),
          ),
          const SizedBox(width: 4),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: SizedBox(
            height: 48,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              itemCount: _sections.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (ctx, i) {
                final active = _activeSectionIdx == i;
                return InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () => _scrollToSection(i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: active
                          ? cs.primary
                          : (isDark ? const Color(0xFF173319) : Colors.white),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: active ? cs.primary : cs.outlineVariant,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        _sections[i],
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: active
                              ? (isDark
                                    ? const Color(0xFF0E2110)
                                    : Colors.white)
                              : cs.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 540),
          child: SingleChildScrollView(
            controller: _scrollController,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                KeyedSubtree(
                  key: _sectionKeys[0],
                  child: _buildProfileHeader(cs),
                ),
                const SizedBox(height: 20),
                KeyedSubtree(
                  key: _sectionKeys[1],
                  child: _buildPersonalDataSection(cs),
                ),
                const SizedBox(height: 20),
                KeyedSubtree(
                  key: _sectionKeys[2],
                  child: _buildHealthSection(cs),
                ),
                const SizedBox(height: 20),
                KeyedSubtree(
                  key: _sectionKeys[3],
                  child: _buildCalorieSection(cs),
                ),
                const SizedBox(height: 20),
                KeyedSubtree(
                  key: _sectionKeys[4],
                  child: _buildHabitSection(cs),
                ),
                const SizedBox(height: 20),
                KeyedSubtree(
                  key: _sectionKeys[5],
                  child: _buildMealPlanSection(cs),
                ),
                const SizedBox(height: 20),
                KeyedSubtree(
                  key: _sectionKeys[6],
                  child: _buildActivitySection(cs),
                ),
                const SizedBox(height: 20),
                _buildSettingsSection(cs),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ==========================================================================
  // SECTION 1: PROFILE HEADER
  // ==========================================================================
  Widget _buildProfileHeader(ColorScheme cs) {
    final initials = _fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((e) => e.isNotEmpty)
        .map((e) => e[0])
        .take(2)
        .join()
        .toUpperCase();
    Widget stat(String value, String label) => Expanded(
      child: Column(
        children: [
          FittedBox(
            child: Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          Text(
            label,
            style: const TextStyle(color: Colors.white70, fontSize: 11),
          ),
        ],
      ),
    );
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Citrus.leaf, Citrus.deepLeaf],
        ),
        boxShadow: [
          BoxShadow(
            color: Citrus.leaf.withAlpha(90),
            blurRadius: 30,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: () {
                  setState(
                    () => _avatarColorIdx =
                        (_avatarColorIdx + 1) % _avatarColors.length,
                  );
                  _saveSetting({'avatarColorIdx': _avatarColorIdx});
                },
                child: CircleAvatar(
                  radius: 30,
                  backgroundColor: _avatarColors[_avatarColorIdx],
                  child: Text(
                    initials.isEmpty ? '?' : initials,
                    style: const TextStyle(
                      color: Citrus.ink,
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _fullName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 21,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      [
                        _streakDays > 0
                            ? '$_streakDays-day streak'
                            : 'Log something to start a streak',
                        if (_memberSince != null)
                          'member since ${monthYear(_memberSince!)}',
                      ].join(', '),
                      style: const TextStyle(color: Citrus.lemon, fontSize: 12),
                    ),
                    Text(
                      _email,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Edit profile',
                onPressed: _openEditPersonalDataSheet,
                icon: const Icon(Icons.edit_outlined, color: Colors.white),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: 170,
            height: 170,
            child: CustomPaint(
              painter: _RingPainter(
                progress: _dailyCalorieTarget == null
                    ? 0.0
                    : (_consumedCalories / _dailyCalorieTarget!).clamp(
                        0.0,
                        1.0,
                      ),
                color: Citrus.lemon,
                bgColor: Colors.white24,
                strokeWidth: 16,
              ),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _dailyCalorieTarget == null
                          ? '$_consumedCalories'
                          : '${math.max(0, _dailyCalorieTarget! - _consumedCalories)}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 38,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      _dailyCalorieTarget == null
                          ? 'kcal eaten today'
                          : 'kcal left today',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              stat(
                _weightKg == null ? '—' : _formatWeight(_weightKg!),
                'Current',
              ),
              stat(
                _goalWeightKg == null ? '—' : _formatWeight(_goalWeightKg!),
                'Goal',
              ),
              stat(
                _bmi == null ? '—' : _bmi!.toStringAsFixed(1),
                _bmi == null ? 'BMI' : 'BMI, $_bmiCategory',
              ),
            ],
          ),
          if (!_hasBody) ...[
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: _openEditPersonalDataSheet,
              icon: const Icon(Icons.person_add_alt_1_outlined, size: 18),
              label: const Text('Complete your profile'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: const BorderSide(color: Colors.white70),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ==========================================================================
  // SECTION 2: PERSONAL DATA
  // ==========================================================================
  Widget _buildPersonalDataSection(ColorScheme cs) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeader(
          'Personal Data',
          Icons.badge_outlined,
          actionLabel: 'Edit',
          onAction: _openEditPersonalDataSheet,
        ),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _infoPill('Gender', _gender ?? '—'),
                    _infoPill('Age', _age == null ? '—' : '$_age yrs'),
                    _infoPill(
                      'Height',
                      _heightCm == null ? '—' : _formatHeight(_heightCm!),
                    ),
                    _infoPill('Goal', _primaryGoal),
                    _infoPill('Activity', _activityLevel),
                    _infoPill('Diet', _dietaryPref),
                    _infoPill('Budget', '${_weeklyBudget.round()} EGP/wk'),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _metricBox(
                        'BMR (Rest)',
                        _bmr == null ? '—' : '${_bmr!.round()} kcal',
                        cs.primary,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _metricBox(
                        'Daily Target',
                        _dailyCalorieTarget == null
                            ? '—'
                            : '$_dailyCalorieTarget kcal',
                        const Color(0xFFFF8B00),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Allergies & Dislikes',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: _openAddAllergyDialog,
                      icon: const Icon(Icons.add, size: 16),
                      label: const Text('Add'),
                    ),
                  ],
                ),
                if (_allergies.isEmpty)
                  Text(
                    'None added.',
                    style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
                  )
                else
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: _allergies
                        .map(
                          (a) => Chip(
                            label: Text(
                              a,
                              style: const TextStyle(fontSize: 12),
                            ),
                            visualDensity: VisualDensity.compact,
                            backgroundColor: const Color(0xFFFF8B00)
                                .withAlpha(32),
                            side: BorderSide.none,
                            onDeleted: () => _removeAllergy(a),
                          ),
                        )
                        .toList(),
                  ),
                const Divider(height: 28),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Weight Progress',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: _openAddWeightModal,
                      icon: const Icon(Icons.add, size: 16),
                      label: const Text('Add entry'),
                    ),
                  ],
                ),
                if (_weightHistory.length < 2)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      'Add at least two weight entries to see your progress.',
                      style: TextStyle(
                        fontSize: 12,
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  )
                else
                  SizedBox(
                    height: 110,
                    width: double.infinity,
                    child: CustomPaint(
                      painter: _LineChartPainter(
                        values: _weightHistory.map((e) => e.kg).toList(),
                        labels: _weightHistory.map((e) => e.date).toList(),
                        color: cs.primary,
                        textColor: cs.onSurfaceVariant,
                      ),
                    ),
                  ),
                ..._weightHistory.reversed
                    .take(5)
                    .map(
                      (e) => ListTile(
                        dense: true,
                        visualDensity: VisualDensity.compact,
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          '${e.date} • ${_formatWeight(e.kg)}',
                          style: const TextStyle(fontSize: 13),
                        ),
                        trailing: IconButton(
                          tooltip: 'Delete entry',
                          icon: const Icon(Icons.delete_outline, size: 18),
                          onPressed: () => _deleteWeight(e),
                        ),
                      ),
                    ),
                const Divider(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Body Measurements',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: _openAddMeasurementModal,
                      icon: const Icon(Icons.straighten, size: 16),
                      label: const Text('Log'),
                    ),
                  ],
                ),
                if (_measurements.isEmpty)
                  Text(
                    'No measurements logged yet.',
                    style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
                  ),
                ..._measurements
                    .take(5)
                    .map(
                      (m) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Waist ${m.waist.round()}cm • Chest ${m.chest.round()}cm',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    softWrap: true,
                                  ),
                                  Text(
                                    'Hips ${m.hips.round()}cm • Fat ${m.bodyFat}%',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    softWrap: true,
                                  ),
                                  Text(
                                    m.date,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: 'Delete entry',
                              icon: const Icon(Icons.delete_outline, size: 18),
                              onPressed: () => _deleteMeasurement(m),
                            ),
                          ],
                        ),
                      ),
                    ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _infoPill(String k, String v) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(10),
      ),
      child: RichText(
        text: TextSpan(
          style: TextStyle(
            fontSize: 12,
            color: Theme.of(context).colorScheme.onSurface,
          ),
          children: [
            TextSpan(
              text: '$k: ',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            TextSpan(
              text: v,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }

  Widget _metricBox(String label, String val, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withAlpha(26),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            val,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================================
  // SECTION 3: HEALTH CONDITIONS & INDICATORS
  // ==========================================================================
  Widget _buildHealthSection(ColorScheme cs) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeader(
          'Health & Medical',
          Icons.health_and_safety_outlined,
          actionLabel: 'Add Condition',
          onAction: _openAddConditionSheet,
        ),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_conditions.isEmpty)
                  Text(
                    'No health conditions recorded.',
                    style: TextStyle(color: cs.onSurfaceVariant),
                  )
                else ...[
                  ..._conditions.map(
                    (c) => Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: cs.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.medical_information_outlined,
                            color: cs.primary,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${c.name} (since ${c.since})',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13.5,
                                  ),
                                ),
                                if (c.notes.isNotEmpty)
                                  Text(
                                    c.notes,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: cs.onSurfaceVariant,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: 'Edit',
                            icon: const Icon(Icons.edit_outlined, size: 18),
                            onPressed: () =>
                                _openAddConditionSheet(existing: c),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close, size: 18),
                            onPressed: () async {
                              if (await _confirmDestructive(
                                'Remove Condition?',
                                'Remove "${c.name}" from your profile?',
                              )) {
                                setState(() {
                                  _conditions.remove(c);
                                  _dayMeals = _buildMealsForMode(
                                    _globalPlanMode,
                                  );
                                });
                                _save(
                                  () => ProfileService.instance.delete(
                                    'conditions',
                                    c.id,
                                  ),
                                );
                                _showToast('Condition removed');
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: cs.primary.withAlpha(28),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: cs.primary.withAlpha(70)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.auto_awesome,
                              size: 16,
                              color: cs.primary,
                            ),
                            const SizedBox(width: 6),
                            const Expanded(
                              child: Text(
                                'Nutrition tip for your condition',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _conditions.map((e) => e.nutritionTip).join(' '),
                          style: const TextStyle(fontSize: 12),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'This is not medical advice. Consult your doctor.',
                          style: TextStyle(
                            fontSize: 11,
                            fontStyle: FontStyle.italic,
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const Divider(height: 26),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Medications (linked to Habits)',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: _openAddMedModal,
                      icon: const Icon(Icons.add, size: 16),
                      label: const Text('Add'),
                    ),
                  ],
                ),
                ..._medications.map(
                  (m) => ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.medication_outlined, color: cs.primary),
                    title: Text(
                      '${m.name} • ${m.dose}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13.5,
                      ),
                    ),
                    subtitle: Text(
                      'Daily at ${m.time}',
                      style: const TextStyle(fontSize: 12),
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline, size: 18),
                      onPressed: () async {
                        if (await _confirmDestructive(
                          'Delete Medication?',
                          'Remove ${m.name}?',
                        )) {
                          setState(() => _medications.remove(m));
                          _save(
                            () => ProfileService.instance.delete(
                              'medications',
                              m.id,
                            ),
                          );
                          _syncReminders();
                          _showToast('Medication removed');
                        }
                      },
                    ),
                  ),
                ),
                const Divider(height: 24),
                const Text(
                  'Health Indicators',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                ),
                const SizedBox(height: 10),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _indicators.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 1.38,
                  ),
                  itemBuilder: (ctx, i) {
                    final ind = _indicators[i];
                    return Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: ind.color.withAlpha(24),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Icon(ind.icon, size: 18, color: ind.color),
                              InkWell(
                                onTap: () => _openAddIndicatorModal(ind),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: ind.color.withAlpha(45),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    '+ Add',
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                      color: ind.color,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const Spacer(),
                          Text(
                            ind.latestValue.isEmpty
                                ? '—'
                                : '${ind.latestValue} ${ind.unit}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                          ),
                          Text(
                            ind.name,
                            style: TextStyle(
                              fontSize: 11,
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 4),
                          SizedBox(
                            height: 18,
                            width: double.infinity,
                            child: CustomPaint(
                              painter: _SparklinePainter(
                                ind.history,
                                ind.color,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ==========================================================================
  // SECTION 4: CALORIE & NUTRITION TRACKER
  // ==========================================================================
  Widget _buildCalorieSection(ColorScheme cs) {
    final target = _dailyCalorieTarget;
    final eaten = _selCalories;
    final remaining = target == null ? 0 : (target - eaten).clamp(0, 9999);
    final progress = target == null ? 0.0 : (eaten / target).clamp(0.0, 1.0);
    final dateLabel = _selectedDayOffset == 0
        ? 'Today'
        : (_selectedDayOffset == -1
              ? 'Yesterday'
              : '${_selectedDayOffset.abs()} days ago');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeader('Calories & Nutrition', Icons.pie_chart_outline),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.chevron_left),
                      onPressed: _selectedDayOffset > -59
                          ? () => setState(() => _selectedDayOffset--)
                          : null,
                    ),
                    Text(
                      dateLabel,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.chevron_right),
                      onPressed: _selectedDayOffset < 0
                          ? () => setState(() => _selectedDayOffset++)
                          : null,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 165,
                  width: 165,
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: progress),
                    duration: const Duration(milliseconds: 650),
                    curve: Curves.easeOutCubic,
                    builder: (ctx, val, _) => CustomPaint(
                      painter: _RingPainter(
                        progress: val,
                        color: cs.primary,
                        bgColor: cs.surfaceContainerHighest,
                        strokeWidth: 14,
                      ),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              target == null ? '$eaten' : '$remaining',
                              style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              target == null ? 'kcal eaten' : 'kcal left',
                              style: TextStyle(
                                fontSize: 12,
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              target == null
                                  ? 'Complete your profile for a target'
                                  : '$eaten / $target',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: cs.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: _macroBar(
                        'Protein',
                        _selProtein,
                        _targetProtein,
                        const Color(0xFF7FA01B),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _macroBar(
                        'Carbs',
                        _selCarbs,
                        _targetCarbs,
                        const Color(0xFFFF8B00),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _macroBar(
                        'Fats',
                        _selFats,
                        _targetFats,
                        const Color(0xFFFF8B00),
                      ),
                    ),
                  ],
                ),
                const Divider(height: 28),
                ...['Breakfast', 'Lunch', 'Dinner', 'Snacks'].map((mealType) {
                  final items = _selectedLogs
                      .where((f) => f.mealType == mealType)
                      .toList();
                  final mealKcal = items.fold(0, (s, e) => s + e.kcal);
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: cs.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  mealType,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14,
                                  ),
                                ),
                                Text(
                                  '$mealKcal kcal • ${items.length} item(s)',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    color: cs.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                            FilledButton.tonalIcon(
                              onPressed: () => _openAddFoodSheet(mealType),
                              icon: const Icon(Icons.add, size: 16),
                              label: const Text('Add'),
                              style: FilledButton.styleFrom(
                                visualDensity: VisualDensity.compact,
                              ),
                            ),
                          ],
                        ),
                        if (items.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          ...items.map(
                            (item) => Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    '• ${item.name}',
                                    style: const TextStyle(fontSize: 12.5),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                Text(
                                  '${item.kcal} kcal',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: cs.onSurfaceVariant,
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.close, size: 15),
                                  visualDensity: VisualDensity.compact,
                                  onPressed: () => _removeFood(item),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  );
                }),
                const SizedBox(height: 8),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Weekly Calories',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13.5,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Builder(
                  builder: (_) {
                    final values = _weeklyCalorieValues();
                    return _buildWeeklyBarChart(
                      values: values,
                      labels: _lastSevenLabels(),
                      maxVal: math.max(
                        math.max(
                          _dailyCalorieTarget ?? 0,
                          values.reduce(math.max),
                        ),
                        1,
                      ),
                      color: cs.primary,
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _macroBar(String label, int val, int? target, Color color) {
    final pct = target == null || target == 0
        ? 0.0
        : (val / target).clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
            if (target != null)
              Text(
                '${(pct * 100).round()}%',
                style: TextStyle(
                  fontSize: 11,
                  color: color,
                  fontWeight: FontWeight.w700,
                ),
              ),
          ],
        ),
        const SizedBox(height: 5),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: pct,
            minHeight: 7,
            color: color,
            backgroundColor: color.withAlpha(40),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          target == null ? '${val}g' : '${val}g / ${target}g',
          style: TextStyle(
            fontSize: 11,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  // ==========================================================================
  // SECTION 5: HABIT TRACKER
  // ==========================================================================
  Widget _buildHabitSection(ColorScheme cs) {
    final waterPct = (_waterGlasses / _waterGoal).clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeader(
          'Habit Tracker',
          Icons.check_circle_outline,
          actionLabel: 'Custom Habit',
          onAction: _openAddHabitModal,
        ),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFF38BDF8).withAlpha(24),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 54,
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: const Color(0xFF38BDF8),
                            width: 2,
                          ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 350),
                            height: 50 * waterPct,
                            decoration: BoxDecoration(
                              color: const Color(0xFF38BDF8).withAlpha(180),
                              borderRadius: const BorderRadius.vertical(
                                bottom: Radius.circular(8),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Water Intake',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 14.5,
                              ),
                            ),
                            Text(
                              '$_waterGlasses / $_waterGoal glasses (${_waterGlasses * 250} ml)',
                              style: TextStyle(
                                fontSize: 12,
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton.filledTonal(
                        onPressed: _waterGlasses > 0
                            ? () => _updateToday({'water': _waterGlasses - 1})
                            : null,
                        style: IconButton.styleFrom(
                          foregroundColor: Colors.white,
                        ),
                        icon: const Icon(
                          Icons.remove,
                          size: 20,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 6),
                      IconButton.filled(
                        style: IconButton.styleFrom(
                          foregroundColor: Colors.white,
                        ),
                        onPressed: () {
                          _updateToday({'water': _waterGlasses + 1});
                          if (_waterGlasses == _waterGoal) {
                            _showToast('Daily hydration goal reached!');
                          }
                        },
                        icon: const Icon(
                          Icons.add,
                          size: 20,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFD900).withAlpha(26),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.bedtime,
                        color: Color(0xFFFFD900),
                        size: 26,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _lastSleepHours == null
                                  ? 'Sleep • not logged today'
                                  : 'Sleep • ${_lastSleepHours!.toStringAsFixed(1)} hrs',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              'Log how long you slept last night',
                              style: TextStyle(
                                fontSize: 12,
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      OutlinedButton(
                        onPressed: _openLogSleepModal,
                        child: const Text('Log Sleep'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Medications & Supplements',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
                ),
                const SizedBox(height: 6),
                if (_medications.isEmpty)
                  Text(
                    'No medications added yet. Add them under Health & Medical.',
                    style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
                  ),
                ..._medications.map(
                  (m) => CheckboxListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    value: m.takenToday,
                    onChanged: (v) => _setMedTaken(m, v ?? false),
                    title: Text(
                      '${m.name} (${m.dose})',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13.5,
                        decoration: m.takenToday
                            ? TextDecoration.lineThrough
                            : null,
                        color: m.takenToday ? cs.onSurfaceVariant : null,
                      ),
                    ),
                    subtitle: Text(
                      'Reminder: ${m.time}',
                      style: const TextStyle(fontSize: 11.5),
                    ),
                    secondary: Switch(
                      value: m.reminderOn,
                      onChanged: (v) => _setMedReminder(m, v),
                    ),
                  ),
                ),
                const Divider(height: 22),
                const Text(
                  'Meal Reminders (long-press to change time)',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _mealReminders.entries.map((entry) {
                    final on = entry.value['on'] as bool;
                    return GestureDetector(
                      onLongPress: () => _pickMealTime(entry.key),
                      child: FilterChip(
                        selected: on,
                        label: Text(
                          '${entry.key} • ${entry.value['time']}',
                          style: const TextStyle(fontSize: 12),
                        ),
                        onSelected: (v) => _setMealReminder(entry.key, v),
                      ),
                    );
                  }).toList(),
                ),
                if (_customHabits.isNotEmpty) ...[
                  const Divider(height: 22),
                  const Text(
                    'Custom Habits',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13.5,
                    ),
                  ),
                  ..._customHabits.map(
                    (h) => ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(h.icon, color: cs.primary),
                      title: Text(
                        h.name,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          decoration: h.completedToday
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                      subtitle: Text(
                        '${h.target} • ${h.time}',
                        style: const TextStyle(fontSize: 11.5),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: 'Delete habit',
                            icon: const Icon(Icons.delete_outline, size: 18),
                            onPressed: () => _deleteHabit(h),
                          ),
                          IconButton(
                            icon: Icon(
                              h.completedToday
                                  ? Icons.check_circle
                                  : Icons.radio_button_unchecked,
                              color: cs.primary,
                            ),
                            onPressed: () => _toggleHabit(h),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                const Divider(height: 22),
                const Text(
                  '14-Day Consistency Heatmap',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: _heatmapLevels().map((lvl) {
                    final alphas = [30, 90, 165, 255];
                    return Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        color: cs.primary.withAlpha(alphas[lvl.clamp(0, 3)]),
                        borderRadius: BorderRadius.circular(5),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ==========================================================================
  // SECTION 6: WEEKLY MEAL PLAN
  // ==========================================================================
  Widget _buildMealPlanSection(ColorScheme cs) {
    final plannedKcal = _dayMeals
        .where((m) => !m.skipped)
        .fold(0, (s, m) => s + m.kcal);
    final totalCost = _dayMeals
        .where((m) => !m.skipped)
        .fold(0.0, (s, m) => s + m.price);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeader(
          'Weekly Meal Plan',
          Icons.calendar_month_outlined,
          actionLabel: 'Regenerate',
          onAction: () {
            setState(() => _dayMeals = _buildMealsForMode(_globalPlanMode));
            _showToast('Meal plan regenerated for your profile & goals');
          },
        ),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(_weekDays.length, (i) {
                    final sel = _selectedPlanDayIdx == i;
                    return InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => setState(() {
                        _selectedPlanDayIdx = i;
                        _dayMeals = _buildMealsForMode(_globalPlanMode);
                      }),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: sel ? cs.primary : cs.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          _weekDays[i],
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: sel
                                ? (widget.isDarkMode
                                      ? const Color(0xFF0E2110)
                                      : Colors.white)
                                : cs.onSurface,
                          ),
                        ),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Plan Mode (All Meals)',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: PlanMode.values.map((m) {
                    final sel = _globalPlanMode == m;
                    return ChoiceChip(
                      selected: sel,
                      label: Text(
                        _modeLabel(m),
                        style: const TextStyle(fontSize: 11.5),
                      ),
                      onSelected: (_) => setState(() {
                        _globalPlanMode = m;
                        _dayMeals = _buildMealsForMode(m);
                      }),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: cs.primary.withAlpha(28),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _dailyCalorieTarget == null
                            ? 'Planned: $plannedKcal kcal'
                            : 'Planned: $plannedKcal / $_dailyCalorieTarget kcal',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                      if (totalCost > 0)
                        Text(
                          '${totalCost.round()} EGP/day',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                            color: cs.primary,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                if (_dayMeals.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Center(
                      child: Text(
                        _products.isEmpty
                            ? 'Loading meals from the menu...'
                            : 'No matching meals found for your preferences.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12.5,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                ..._dayMeals.map(
                  (meal) => Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: meal.skipped
                          ? cs.surfaceContainerHighest.withAlpha(110)
                          : cs.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(14),
                      border: _isEaten(meal)
                          ? Border.all(color: cs.primary, width: 1.5)
                          : null,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (meal.imageUrl != null) ...[
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.network(
                              meal.imageUrl!,
                              width: 96,
                              height: 96,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(
                                width: 96,
                                height: 96,
                                color: cs.surface,
                                child: const Icon(Icons.restaurant, size: 32),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                        ],
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        meal.slot,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 13,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 7,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: cs.primary.withAlpha(35),
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        child: Text(
                                          _modeLabel(meal.mode),
                                          style: TextStyle(
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w700,
                                            color: cs.primary,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  Text(
                                    '${meal.kcal} kcal',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 12.5,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                meal.title,
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                  decoration: meal.skipped
                                      ? TextDecoration.lineThrough
                                      : null,
                                ),
                              ),
                              Text(
                                meal.subtitle,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'P: ${meal.protein}g • C: ${meal.carbs}g • F: ${meal.fats}g ${meal.price > 0 ? "• ${meal.price.round()} EGP" : ""}',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: [
                                  if (meal.productId != null)
                                    FilledButton.tonalIcon(
                                      onPressed: () => _addToCart(meal),
                                      icon: const Icon(
                                        Icons.add_shopping_cart,
                                        size: 15,
                                      ),
                                      label: const Text(
                                        'Add to cart',
                                        style: TextStyle(fontSize: 11.5),
                                      ),
                                      style: FilledButton.styleFrom(
                                        visualDensity: VisualDensity.compact,
                                      ),
                                    ),
                                  OutlinedButton(
                                    onPressed: _isEaten(meal)
                                        ? null
                                        : () {
                                            setState(
                                              () => meal.skipped = false,
                                            );
                                            _addFoodLog(
                                              name: meal.title,
                                              mealType: meal.slot == 'Snack'
                                                  ? 'Snacks'
                                                  : meal.slot,
                                              kcal: meal.kcal,
                                              protein: meal.protein,
                                              carbs: meal.carbs,
                                              fats: meal.fats,
                                              dateKey: _todayKey,
                                            );
                                            _showToast(
                                              '${meal.title} logged to Calories!',
                                            );
                                          },
                                    style: OutlinedButton.styleFrom(
                                      visualDensity: VisualDensity.compact,
                                    ),
                                    child: Text(
                                      _isEaten(meal) ? 'Eaten ✓' : 'Mark Eaten',
                                      style: const TextStyle(fontSize: 11.5),
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: () {
                                      final next =
                                          PlanMode.values[(meal.mode.index +
                                                  1) %
                                              PlanMode.values.length];
                                      final match = _buildMealsForMode(next)
                                          .where((e) => e.slot == meal.slot);
                                      if (match.isEmpty) return;
                                      final fresh = match.first;
                                      setState(() {
                                        meal.mode = next;
                                        meal.title = fresh.title;
                                        meal.subtitle = fresh.subtitle;
                                        meal.price = fresh.price;
                                        meal.productId = fresh.productId;
                                        meal.imageUrl = fresh.imageUrl;
                                        meal.kcal = fresh.kcal;
                                        meal.protein = fresh.protein;
                                        meal.carbs = fresh.carbs;
                                        meal.fats = fresh.fats;
                                      });
                                    },
                                    style: TextButton.styleFrom(
                                      visualDensity: VisualDensity.compact,
                                    ),
                                    child: const Text(
                                      'Mode',
                                      style: TextStyle(fontSize: 11.5),
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: () => setState(
                                      () => meal.skipped = !meal.skipped,
                                    ),
                                    style: TextButton.styleFrom(
                                      visualDensity: VisualDensity.compact,
                                    ),
                                    child: Text(
                                      meal.skipped ? 'Undo' : 'Skip',
                                      style: const TextStyle(fontSize: 11.5),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _dayMeals.isEmpty
                            ? null
                            : () {
                                for (final m in _dayMeals.where(
                                  (e) => !e.skipped && e.price > 0,
                                )) {
                                  _addToCart(m, silent: true);
                                }
                                _openCart();
                              },
                        icon: const Icon(Icons.shopping_bag_outlined, size: 17),
                        label: const Text('Order / Cart Day'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  String _modeLabel(PlanMode m) {
    switch (m) {
      case PlanMode.restaurant:
        return 'Restaurant';
      case PlanMode.supermarket:
        return 'NutriVerse Market';
      case PlanMode.cookOwn:
        return 'Cook Own';
      case PlanMode.general:
        return 'General Plan';
    }
  }

  void _addToCart(PlannedMeal meal, {bool silent = false}) {
    final matches = _products.where((p) => p.id == meal.productId);
    if (matches.isEmpty) return;
    final added = cart.add(matches.first);
    if (!silent) {
      _showToast(
        added ? 'Added "${meal.title}" to cart' : 'No more stock available',
        isError: !added,
      );
    }
  }

  // ==========================================================================
  // SECTION 7: ACTIVITY PLAN
  // ==========================================================================
  Widget _buildActivitySection(ColorScheme cs) {
    final stepPct = (_todaySteps / _stepGoal).clamp(0.0, 1.0);
    final distanceKm = (_todaySteps * 0.00075).toStringAsFixed(1);
    final netCalories = _consumedCalories - _burnedCalories;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeader('Activity Plan', Icons.directions_run),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    SizedBox(
                      width: 96,
                      height: 96,
                      child: CustomPaint(
                        painter: _RingPainter(
                          progress: stepPct,
                          color: const Color(0xFFFF8B00),
                          bgColor: cs.surfaceContainerHighest,
                          strokeWidth: 10,
                        ),
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '$_todaySteps',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 15,
                                ),
                              ),
                              Text(
                                '/ $_stepGoal',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Today\'s Activity',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Burned: $_burnedCalories kcal • $_activeMinutes min',
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            'Distance: $distanceKm km',
                            style: TextStyle(
                              fontSize: 12,
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                          if (_pedoStatus == 'denied')
                            TextButton.icon(
                              onPressed: _enableStepCounting,
                              icon: const Icon(Icons.directions_walk, size: 16),
                              label: const Text('Allow step counting'),
                              style: TextButton.styleFrom(
                                visualDensity: VisualDensity.compact,
                              ),
                            )
                          else if (_pedoStatus == 'unavailable')
                            Text(
                              'No step sensor here. Add steps by hand.',
                              style: TextStyle(
                                fontSize: 11,
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: cs.primary.withAlpha(28),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              'Net Calories: $netCalories kcal (Eaten - Burned)',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: cs.primary,
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          TextButton.icon(
                            onPressed: _openAddStepsModal,
                            icon: const Icon(Icons.add, size: 16),
                            label: const Text('Add steps'),
                            style: TextButton.styleFrom(
                              visualDensity: VisualDensity.compact,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Builder(
                  builder: (_) {
                    final values = _weeklyStepValues();
                    return _buildWeeklyBarChart(
                      values: values,
                      labels: _lastSevenLabels(),
                      maxVal: math.max(
                        math.max(_stepGoal, values.reduce(math.max)),
                        1,
                      ),
                      color: const Color(0xFFFF8B00),
                    );
                  },
                ),
                const Divider(height: 26),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      '4-Week Walking Plan',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                    DropdownButton<int>(
                      value: _walkWeekIdx,
                      underline: const SizedBox(),
                      items: List.generate(
                        4,
                        (i) => DropdownMenuItem(
                          value: i,
                          child: Text(
                            'Week ${i + 1}: ${_walkPlanTargets[i]}',
                            style: const TextStyle(fontSize: 12.5),
                          ),
                        ),
                      ),
                      onChanged: (v) {
                        setState(() => _walkWeekIdx = v ?? 0);
                        _saveSetting({'walkWeekIdx': _walkWeekIdx});
                      },
                    ),
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(
                    7,
                    (i) => InkWell(
                      onTap: () {
                        setState(
                          () => _walkDaysChecked[i] = !_walkDaysChecked[i],
                        );
                        _saveSetting({
                          'walkDays': _walkDaysChecked,
                          'walkWeekStart': _mondayKey(),
                        });
                      },
                      child: Column(
                        children: [
                          Text(
                            _weekDays[i][0],
                            style: TextStyle(
                              fontSize: 11,
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Icon(
                            _walkDaysChecked[i]
                                ? Icons.check_circle
                                : Icons.radio_button_unchecked,
                            color: _walkDaysChecked[i]
                                ? cs.primary
                                : cs.outline,
                            size: 22,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: cs.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Live Walk Tracker',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13.5,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${(_walkSeconds ~/ 60).toString().padLeft(2, '0')}:${(_walkSeconds % 60).toString().padLeft(2, '0')} • ~${(_walkSeconds * 0.08).round()} kcal (estimate)',
                              style: TextStyle(
                                fontSize: 12,
                                color: cs.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      FilledButton.icon(
                        onPressed: _toggleWalkTimer,
                        icon: Icon(
                          _isWalking ? Icons.pause : Icons.play_arrow,
                          size: 18,
                        ),
                        label: Text(_isWalking ? 'Pause' : 'Start Walk'),
                      ),
                      if (_walkSeconds > 0) ...[
                        const SizedBox(width: 6),
                        IconButton(
                          tooltip: 'Finish & Save Walk',
                          onPressed: _stopAndSaveWalk,
                          icon: const Icon(
                            Icons.stop_circle,
                            color: Color(0xFFEF4444),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const Divider(height: 26),
                const Text(
                  'Home Workouts',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                ),
                const SizedBox(height: 8),
                ..._workouts.map(
                  (w) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 2,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      tileColor: cs.surfaceContainerHighest,
                      leading: CircleAvatar(
                        backgroundColor: w.completed
                            ? cs.primary.withAlpha(45)
                            : cs.primary.withAlpha(25),
                        child: Icon(
                          w.completed ? Icons.check : Icons.fitness_center,
                          color: cs.primary,
                          size: 20,
                        ),
                      ),
                      title: Text(
                        w.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13.5,
                        ),
                      ),
                      subtitle: Text(
                        '${w.durationMin} min • ${w.level} • ${w.calories} kcal • No Equipment',
                        style: const TextStyle(fontSize: 11.5),
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _openWorkoutDetailSheet(w),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _toggleWalkTimer() {
    if (_isWalking) {
      _walkTimer?.cancel();
      setState(() => _isWalking = false);
    } else {
      setState(() => _isWalking = true);
      _walkTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        setState(() => _walkSeconds++);
      });
    }
  }

  void _stopAndSaveWalk() {
    _walkTimer?.cancel();
    // When the phone's step sensor is on it already counts these steps.
    const addedSteps = 0; // steps only come from the phone's sensor or by hand
    final addedKcal = (_walkSeconds * 0.08).round().clamp(1, 500);
    final addedMinutes = (_walkSeconds / 60).ceil();
    setState(() {
      _isWalking = false;
      _walkSeconds = 0;
    });
    _updateToday({
      'steps': _manualSteps + addedSteps,
      'burned': _burnedCalories + addedKcal,
      'activeMin': _activeMinutes + addedMinutes,
    });
    _showToast(
      addedSteps == 0
          ? 'Walk saved! +$addedKcal kcal burned.'
          : 'Walk saved! +$addedSteps steps, +$addedKcal kcal burned.',
    );
  }

  // ==========================================================================
  // SECTION 8: SETTINGS SHORTCUTS
  // ==========================================================================
  Widget _buildSettingsSection(ColorScheme cs) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeader('Settings & Sharing', Icons.settings_outlined),
        Card(
          child: Column(
            children: [
              SwitchListTile(
                secondary: const Icon(Icons.notifications_outlined),
                title: const Text(
                  'Notifications & Reminders',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
                value: _notificationsEnabled,
                onChanged: (v) {
                  setState(() => _notificationsEnabled = v);
                  _saveSetting({'notificationsEnabled': v});
                  _syncReminders(ask: v);
                  _showToast(
                    v ? 'Notifications enabled' : 'Notifications paused',
                  );
                },
              ),
              SwitchListTile(
                secondary: const Icon(Icons.dark_mode_outlined),
                title: const Text(
                  'Dark Mode',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
                value: widget.isDarkMode,
                onChanged: _setDark,
              ),
              ListTile(
                leading: const Icon(Icons.language),
                title: const Text(
                  'Language',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
                trailing: ValueListenableBuilder<Locale>(
                  valueListenable: appLocale,
                  builder: (_, __, ___) => m.Text(
                    isArabic ? 'العربية' : 'English',
                    style: TextStyle(
                      color: cs.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                onTap: _openLanguageSheet,
              ),
              ListTile(
                leading: const Icon(Icons.notifications_active_outlined),
                title: const Text(
                  'Send a test notification',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
                subtitle: const Text(
                  'Check that reminders reach your phone',
                  style: TextStyle(fontSize: 12),
                ),
                onTap: _sendTestNotification,
              ),
              ListTile(
                leading: const Icon(Icons.straighten),
                title: const Text(
                  'Units',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
                trailing: Text(
                  _useMetricWeight ? 'Metric (kg/cm)' : 'Imperial (lb/ft)',
                  style: TextStyle(
                    color: cs.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                onTap: () {
                  setState(() {
                    _useMetricWeight = !_useMetricWeight;
                    _useMetricHeight = !_useMetricHeight;
                  });
                  _saveSetting({'useMetric': _useMetricWeight});
                  _showToast(
                    'Switched to ${_useMetricWeight ? "Metric" : "Imperial"} units',
                  );
                },
              ),
              ListTile(
                leading: Icon(Icons.share_outlined, color: cs.primary),
                title: const Text(
                  'Share Progress with My Doctor',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: _openDoctorReportSheet,
              ),
              ListTile(
                leading: const Icon(Icons.privacy_tip_outlined),
                title: const Text(
                  'Privacy & Data Security',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: _openPrivacySheet,
              ),
              ListTile(
                leading: const Icon(
                  Icons.delete_forever_outlined,
                  color: Color(0xFFEF4444),
                ),
                title: const Text(
                  'Delete account',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFEF4444),
                  ),
                ),
                subtitle: const Text(
                  'Permanently delete your account and all your data',
                  style: TextStyle(fontSize: 12),
                ),
                onTap: _openDeleteAccountDialog,
              ),
              ListTile(
                leading: const Icon(Icons.logout, color: Color(0xFFFF8B00)),
                title: const Text(
                  'Log Out',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFFF8B00),
                  ),
                ),
                onTap: _logout,
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ==========================================================================
  // SHARED UI HELPERS
  // ==========================================================================
  Widget _sectionHeader(
    String title,
    IconData icon, {
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: Citrus.tangerine.withAlpha(40),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 18, color: Citrus.tangerine),
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          if (actionLabel != null && onAction != null)
            TextButton(onPressed: onAction, child: Text(actionLabel)),
        ],
      ),
    );
  }

  Widget _buildWeeklyBarChart({
    required List<int> values,
    required List<String> labels,
    required int maxVal,
    required Color color,
  }) {
    return SizedBox(
      height: 82,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(values.length, (i) {
          final h = ((values[i] / maxVal).clamp(0.08, 1.0)) * 56;
          final isToday = i == values.length - 1;
          return Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 400),
                width: 22,
                height: h,
                decoration: BoxDecoration(
                  color: isToday ? color : color.withAlpha(90),
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              const SizedBox(height: 5),
              Text(
                labels[i],
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: isToday ? FontWeight.w800 : FontWeight.w500,
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  // ==========================================================================
  // INTERACTIVE MODALS & BOTTOM SHEETS
  // ==========================================================================
  void _openEditPersonalDataSheet() {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController(text: _fullName);
    final phoneCtrl = TextEditingController(text: _phone);
    final ageCtrl = TextEditingController(text: _age?.toString() ?? '');
    final heightCtrl = TextEditingController(
      text: _heightCm == null ? '' : '${_heightCm!.round()}',
    );
    final weightCtrl = TextEditingController(
      text: _weightKg?.toStringAsFixed(1) ?? '',
    );
    final goalWeightCtrl = TextEditingController(
      text: _goalWeightKg?.toStringAsFixed(1) ?? '',
    );
    final budgetCtrl = TextEditingController(text: '${_weeklyBudget.round()}');
    final stepGoalCtrl = TextEditingController(text: '$_stepGoal');
    final waterGoalCtrl = TextEditingController(text: '$_waterGoal');

    String? gender = _gender;
    String goal = _primaryGoal;
    String activity = _activityLevel;
    String diet = _dietaryPref;

    String? range(String? v, double min, double max) {
      final n = _tryNum(v);
      return (n == null || n < min || n > max) ? 'Invalid' : null;
    }

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          0,
          20,
          MediaQuery.of(ctx).viewInsets.bottom + 20,
        ),
        child: StatefulBuilder(
          builder: (ctx, setSheetState) => SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Edit Personal Data',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Full Name',
                      border: OutlineInputBorder(),
                    ),
                    validator: Validators.fullName,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: phoneCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Mobile Number',
                      border: OutlineInputBorder(),
                    ),
                    validator: Validators.phone,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: gender,
                          decoration: const InputDecoration(
                            labelText: 'Gender',
                            border: OutlineInputBorder(),
                          ),
                          items: ['Female', 'Male']
                              .map(
                                (e) =>
                                    DropdownMenuItem(value: e, child: Text(e)),
                              )
                              .toList(),
                          validator: (v) => v == null ? 'Select' : null,
                          onChanged: (v) => setSheetState(() => gender = v),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextFormField(
                          controller: ageCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Age',
                            border: OutlineInputBorder(),
                          ),
                          validator: (v) {
                            final n = int.tryParse((v ?? '').trim());
                            return (n == null || n < 12 || n > 110)
                                ? '12-110'
                                : null;
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: heightCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Height (cm)',
                            border: OutlineInputBorder(),
                          ),
                          validator: (v) => range(v, 100, 240),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextFormField(
                          controller: weightCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Weight (kg)',
                            border: OutlineInputBorder(),
                          ),
                          validator: (v) => range(v, 30, 250),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextFormField(
                          controller: goalWeightCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Goal (kg)',
                            border: OutlineInputBorder(),
                          ),
                          validator: (v) => range(v, 30, 250),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: goal,
                    decoration: const InputDecoration(
                      labelText: 'Primary Goal',
                      border: OutlineInputBorder(),
                    ),
                    items:
                        [
                              'Lose weight',
                              'Maintain',
                              'Gain muscle',
                              'Improve health',
                            ]
                            .map(
                              (e) => DropdownMenuItem(value: e, child: Text(e)),
                            )
                            .toList(),
                    onChanged: (v) => setSheetState(() => goal = v!),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: activity,
                          decoration: const InputDecoration(
                            labelText: 'Activity',
                            border: OutlineInputBorder(),
                          ),
                          items:
                              [
                                    'Sedentary',
                                    'Light',
                                    'Moderate',
                                    'Active',
                                    'Very active',
                                  ]
                                  .map(
                                    (e) => DropdownMenuItem(
                                      value: e,
                                      child: Text(e),
                                    ),
                                  )
                                  .toList(),
                          onChanged: (v) => setSheetState(() => activity = v!),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: diet,
                          decoration: const InputDecoration(
                            labelText: 'Diet',
                            border: OutlineInputBorder(),
                          ),
                          items:
                              [
                                    'Standard',
                                    'Vegetarian',
                                    'Vegan',
                                    'Keto',
                                    'Halal',
                                  ]
                                  .map(
                                    (e) => DropdownMenuItem(
                                      value: e,
                                      child: Text(e),
                                    ),
                                  )
                                  .toList(),
                          onChanged: (v) => setSheetState(() => diet = v!),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: budgetCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Weekly Food Budget (EGP)',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => range(v, 0, 1000000),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: stepGoalCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Daily steps goal',
                            border: OutlineInputBorder(),
                          ),
                          validator: (v) => range(v, 1000, 50000),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextFormField(
                          controller: waterGoalCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Water goal (glasses)',
                            border: OutlineInputBorder(),
                          ),
                          validator: (v) => range(v, 1, 30),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: const Text('Cancel'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton(
                          onPressed: () {
                            if (!formKey.currentState!.validate()) return;
                            final newWeight = _tryNum(weightCtrl.text)!;
                            final weightChanged =
                                _weightKg == null ||
                                (_weightKg! - newWeight).abs() > 0.001;
                            setState(() {
                              _fullName = nameCtrl.text.trim().replaceAll(
                                RegExp(r'\s+'),
                                ' ',
                              );
                              _phone =
                                  Validators.normalizePhone(phoneCtrl.text) ??
                                  _phone;
                              _gender = gender;
                              _age = int.parse(ageCtrl.text.trim());
                              _heightCm = _tryNum(heightCtrl.text)!;
                              _weightKg = newWeight;
                              _goalWeightKg = _tryNum(goalWeightCtrl.text)!;
                              _primaryGoal = goal;
                              _activityLevel = activity;
                              _dietaryPref = diet;
                              _weeklyBudget =
                                  _tryNum(budgetCtrl.text) ?? _weeklyBudget;
                              _stepGoal = _tryNum(stepGoalCtrl.text)!.round();
                              _waterGoal = _tryNum(waterGoalCtrl.text)!.round();
                              if (weightChanged) _addWeightEntry(newWeight);
                            });
                            _saveProfileFields();
                            FirebaseAuth.instance.currentUser
                                ?.updateDisplayName(_fullName)
                                .catchError((Object _) {});
                            Navigator.pop(ctx);
                            _showToast('Profile & calorie targets updated!');
                          },
                          child: const Text('Save Changes'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _openAddWeightModal() {
    final ctrl = TextEditingController(
      text: _weightKg?.toStringAsFixed(1) ?? '',
    );
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Weight Entry'),
        content: TextField(
          controller: ctrl,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
            labelText: 'Weight (kg)',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final val = _tryNum(ctrl.text);
              if (val == null || val < 30 || val > 250) {
                _showToast(
                  'Enter a valid weight between 30-250 kg',
                  isError: true,
                );
                return;
              }
              setState(() {
                _weightKg = val;
                _addWeightEntry(val);
              });
              _saveSetting({'weightKg': val});
              Navigator.pop(ctx);
              _showToast('Weight logged & BMI recalculated!');
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _openAddMeasurementModal() {
    final waist = TextEditingController();
    final chest = TextEditingController();
    final hips = TextEditingController();
    final fat = TextEditingController();
    const numType = TextInputType.numberWithOptions(decimal: true);
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Log Body Measurements'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: waist,
                keyboardType: numType,
                decoration: const InputDecoration(labelText: 'Waist (cm)'),
              ),
              TextField(
                controller: chest,
                keyboardType: numType,
                decoration: const InputDecoration(labelText: 'Chest (cm)'),
              ),
              TextField(
                controller: hips,
                keyboardType: numType,
                decoration: const InputDecoration(labelText: 'Hips (cm)'),
              ),
              TextField(
                controller: fat,
                keyboardType: numType,
                decoration: const InputDecoration(labelText: 'Body Fat (%)'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final w = _tryNum(waist.text),
                  c = _tryNum(chest.text),
                  h = _tryNum(hips.text),
                  f = _tryNum(fat.text);
              if (w == null ||
                  c == null ||
                  h == null ||
                  f == null ||
                  w <= 0 ||
                  c <= 0 ||
                  h <= 0 ||
                  f <= 0 ||
                  f > 80) {
                _showToast(
                  'Fill in all four measurements with valid numbers',
                  isError: true,
                );
                return;
              }
              final ref = ProfileService.instance.newDoc('measurements');
              final now = DateTime.now();
              setState(() {
                _measurements.insert(
                  0,
                  BodyMeasurement(
                    id: ref.id,
                    at: now,
                    waist: w,
                    chest: c,
                    hips: h,
                    bodyFat: f,
                  ),
                );
              });
              _save(
                () => ProfileService.instance.set(ref, {
                  'at': Timestamp.fromDate(now),
                  'waist': w,
                  'chest': c,
                  'hips': h,
                  'bodyFat': f,
                }),
              );
              Navigator.pop(ctx);
              _showToast('Measurements saved');
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _openAddConditionSheet({HealthCondition? existing}) {
    final presets = {
      'Diabetes Type 2': 'Low-glycemic & low-added-sugar meals prioritized.',
      'Hypertension': 'Low-sodium (<1,500mg/day) options prioritized.',
      'High Cholesterol': 'Low saturated fat & high soluble fiber focus.',
      'Thyroid': 'Balanced iodine & selenium rich foods.',
      'PCOS': 'Anti-inflammatory & balanced-carb plan.',
      'IBS': 'Low-FODMAP gentle ingredients.',
      'Celiac': 'Strict 100% gluten-free meals.',
      'Anemia': 'Iron & Vitamin C rich combinations.',
    };
    final editing = existing != null;
    final notesCtrl = TextEditingController(text: existing?.notes ?? '');
    String selected = (existing != null && presets.containsKey(existing.name))
        ? existing.name
        : presets.keys.first;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          0,
          20,
          MediaQuery.of(ctx).viewInsets.bottom + 20,
        ),
        child: StatefulBuilder(
          builder: (ctx, setS) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                editing ? 'Edit Health Condition' : 'Add Health Condition',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: presets.keys
                    .map(
                      (k) => ChoiceChip(
                        selected: selected == k,
                        label: Text(k),
                        onSelected: (_) => setS(() => selected = k),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: notesCtrl,
                decoration: const InputDecoration(
                  labelText: 'Optional Notes',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 14),
              FilledButton(
                onPressed: () {
                  final cur = existing;
                  if (cur != null) {
                    final idx = _conditions.indexWhere((c) => c.id == cur.id);
                    if (idx == -1) {
                      Navigator.pop(ctx);
                      return;
                    }
                    final updated = HealthCondition(
                      id: cur.id,
                      name: selected,
                      since: cur.since,
                      notes: notesCtrl.text.trim(),
                      nutritionTip: presets[selected]!,
                    );
                    setState(() {
                      _conditions[idx] = updated;
                      _dayMeals = _buildMealsForMode(_globalPlanMode);
                    });
                    _save(
                      () =>
                          ProfileService.instance.update('conditions', cur.id, {
                            'name': updated.name,
                            'notes': updated.notes,
                            'nutritionTip': updated.nutritionTip,
                          }),
                    );
                    Navigator.pop(ctx);
                    _showToast('Condition updated');
                    return;
                  }
                  final ref = ProfileService.instance.newDoc('conditions');
                  final cond = HealthCondition(
                    id: ref.id,
                    name: selected,
                    since: '${DateTime.now().year}',
                    notes: notesCtrl.text.trim(),
                    nutritionTip: presets[selected]!,
                  );
                  setState(() {
                    _conditions.add(cond);
                    _dayMeals = _buildMealsForMode(_globalPlanMode);
                  });
                  _save(
                    () => ProfileService.instance.set(ref, {
                      'name': cond.name,
                      'since': cond.since,
                      'notes': cond.notes,
                      'nutritionTip': cond.nutritionTip,
                      'createdAt': Timestamp.now(),
                    }),
                  );
                  Navigator.pop(ctx);
                  _showToast('$selected added');
                },
                child: Text(editing ? 'Save Changes' : 'Add Condition'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openAddMedModal() {
    final nameCtrl = TextEditingController();
    final doseCtrl = TextEditingController();
    final timeCtrl = TextEditingController(text: '08:00 AM');
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Medication'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Medication Name'),
            ),
            TextField(
              controller: doseCtrl,
              decoration: const InputDecoration(labelText: 'Dose (e.g. 500mg)'),
            ),
            TextField(
              controller: timeCtrl,
              decoration: const InputDecoration(labelText: 'Time'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (nameCtrl.text.trim().isEmpty) return;
              if (parseClockTime(timeCtrl.text) == null) {
                _showToast(
                  'Time looks wrong. Use a format like 08:30 AM',
                  isError: true,
                );
                return;
              }
              final ref = ProfileService.instance.newDoc('medications');
              final med = Medication(
                id: ref.id,
                name: nameCtrl.text.trim(),
                dose: doseCtrl.text.trim().isEmpty
                    ? '1 tab'
                    : doseCtrl.text.trim(),
                time: timeCtrl.text.trim(),
              );
              setState(() => _medications.add(med));
              _save(
                () => ProfileService.instance.set(ref, {
                  'name': med.name,
                  'dose': med.dose,
                  'time': med.time,
                  'reminderOn': true,
                  'createdAt': Timestamp.now(),
                }),
              );
              Navigator.pop(ctx);
              _syncReminders(ask: true);
              _showToast('Medication added & linked to Habits');
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _openAddIndicatorModal(HealthIndicator ind) {
    final isBp = ind.id == 'blood_pressure';
    final ctrl = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Add ${ind.name} Reading'),
        content: TextField(
          controller: ctrl,
          keyboardType: isBp
              ? TextInputType.text
              : const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: 'Value (${ind.unit})',
            hintText: isBp ? 'e.g. 120/80' : null,
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final text = ctrl.text.trim();
              double? parsed;
              if (isBp) {
                final m = RegExp(r'^(\d{2,3})\s*/\s*(\d{2,3})$')
                    .firstMatch(text);
                parsed = m == null ? null : double.parse(m.group(1)!);
                if (m != null) ctrl.text = '${m.group(1)}/${m.group(2)}';
              } else {
                parsed = _tryNum(text);
              }
              if (parsed == null || parsed <= 0) {
                _showToast(
                  isBp ? 'Enter it like 120/80' : 'Enter a valid number',
                  isError: true,
                );
                return;
              }
              final value = isBp ? ctrl.text : text.replaceAll(',', '.');
              setState(() {
                ind.latestValue = value;
                ind.history.add(parsed!);
                if (ind.history.length > 7) ind.history.removeAt(0);
              });
              _save(
                () => ProfileService.instance.update('indicators', ind.id, {
                  'latestValue': value,
                  'history': ind.history,
                  'updatedAt': Timestamp.now(),
                }),
              );
              Navigator.pop(ctx);
              _showToast('${ind.name} updated');
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  /// "Add Food" sheet with two ways to choose a meal:
  ///  0. Describe it - the AI estimates the calories and macros.
  ///  1. Pick it from the NutriVerse menu (real products from Firestore).
  /// Every way ends with the same Save button.
  void _openAddFoodSheet(String mealType) {
    final searchCtrl = TextEditingController();
    var tab = 0;
    _FoodChoice? picked;
    var servings = 1;
    var estimating = false;
    String? estimateError;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) {
          final cs = Theme.of(ctx).colorScheme;
          final query = searchCtrl.text.trim().toLowerCase();

          Widget thumb(_FoodChoice f, double size) => ClipRRect(
            borderRadius: BorderRadius.circular(size / 4),
            child: SizedBox(
              width: size,
              height: size,
              child: f.imageUrl != null
                  ? Image.network(
                      f.imageUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        color: cs.surfaceContainerHighest,
                        child: const Icon(Icons.restaurant),
                      ),
                    )
                  : Container(
                      color: cs.surfaceContainerHighest,
                      alignment: Alignment.center,
                      child: m.Text(
                        f.emoji ?? '🍽️',
                        style: TextStyle(fontSize: size * 0.55),
                      ),
                    ),
            ),
          );

          Widget macro(String label, int v, Color c) => Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: c.withAlpha(32),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  m.Text(
                    '$v',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                      color: c,
                    ),
                  ),
                  Text(
                    label,
                    style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          );

          Widget chosenCard() {
            final f = picked!;
            return Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: cs.primary, width: 1.5),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      thumb(f, 64),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            m.Text(
                              f.label,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 16,
                              ),
                            ),
                            m.Text(
                              f.serving,
                              style: TextStyle(
                                fontSize: 12,
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: tr('Change food'),
                        onPressed: () => setSheet(() {
                          picked = null;
                          servings = 1;
                        }),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      macro('kcal', f.kcal * servings, Citrus.tangerine),
                      const SizedBox(width: 8),
                      macro(
                        'Protein',
                        f.protein * servings,
                        const Color(0xFF38BDF8),
                      ),
                      const SizedBox(width: 8),
                      macro(
                        'Carbs',
                        f.carbs * servings,
                        const Color(0xFFFFB300),
                      ),
                      const SizedBox(width: 8),
                      macro('Fat', f.fats * servings, const Color(0xFFE57373)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('Servings'),
                      const SizedBox(width: 8),
                      IconButton.filledTonal(
                        onPressed: servings > 1
                            ? () => setSheet(() => servings--)
                            : null,
                        icon: const Icon(Icons.remove, size: 18),
                      ),
                      SizedBox(
                        width: 36,
                        child: Center(
                          child: m.Text(
                            '$servings',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                      IconButton.filledTonal(
                        onPressed: servings < 10
                            ? () => setSheet(() => servings++)
                            : null,
                        icon: const Icon(Icons.add, size: 18),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }

          Widget choiceTile(_FoodChoice f) => ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            leading: thumb(f, 48),
            title: m.Text(f.label),
            subtitle: m.Text(
              '${f.serving} \u2022 ${f.kcal} ${tr('kcal')} \u2022 '
              'P ${f.protein} \u2022 C ${f.carbs} \u2022 F ${f.fats}',
              style: const TextStyle(fontSize: 11.5),
            ),
            onTap: () => setSheet(() {
              picked = f;
              servings = 1;
            }),
          );

          Widget searchField(String hint) => TextField(
            controller: searchCtrl,
            onChanged: (_) => setSheet(() {}),
            decoration: InputDecoration(
              hintText: tr(hint),
              prefixIcon: const Icon(Icons.search),
              border: const OutlineInputBorder(),
            ),
          );

          Future<void> runEstimate() async {
            final text = searchCtrl.text.trim();
            if (text.isEmpty) {
              setSheet(() => estimateError = 'Type what you ate first.');
              return;
            }
            FocusScope.of(ctx).unfocus();
            setSheet(() {
              estimating = true;
              estimateError = null;
            });
            try {
              final e = await estimateFood(text);
              setSheet(() {
                picked = _FoodChoice(
                  label: e.name,
                  serving: e.serving,
                  kcal: e.kcal,
                  protein: e.protein,
                  carbs: e.carbs,
                  fats: e.fats,
                  emoji: '✨',
                );
                servings = 1;
                estimating = false;
              });
            } on FoodEstimateException catch (e) {
              setSheet(() {
                estimating = false;
                estimateError = e.message;
              });
            }
          }

          Widget body() {
            if (picked != null) return chosenCard();
            switch (tab) {
              case 0:
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: searchCtrl,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => runEstimate(),
                      decoration: InputDecoration(
                        labelText: tr('What did you eat?'),
                        hintText: tr('e.g. chicken shawarma sandwich'),
                        prefixIcon: const Icon(Icons.edit_note),
                        border: const OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    FilledButton.tonalIcon(
                      onPressed: estimating ? null : runEstimate,
                      icon: estimating
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.auto_awesome, size: 18),
                      label: Text(
                        estimating ? 'Estimating...' : 'Estimate calories',
                      ),
                    ),
                    if (estimateError != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          estimateError!,
                          style: const TextStyle(
                            color: Citrus.bloodOrange,
                            fontSize: 12.5,
                          ),
                        ),
                      ),
                  ],
                );
              default:
                final list = _products
                    .where(
                      (p) =>
                          query.isEmpty || p.name.toLowerCase().contains(query),
                    )
                    .map(_FoodChoice.fromProduct)
                    .toList();
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    searchField('Search the NutriVerse menu'),
                    const SizedBox(height: 6),
                    SizedBox(
                      height: 260,
                      child: list.isEmpty
                          ? Center(
                              child: Text(
                                _products.isEmpty
                                    ? 'Loading the menu...'
                                    : 'No food found with this name.',
                              ),
                            )
                          : ListView(
                              children: [for (final f in list) choiceTile(f)],
                            ),
                    ),
                  ],
                );
            }
          }

          return Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              0,
              20,
              MediaQuery.of(ctx).viewInsets.bottom + 20,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Add Food to $mealType',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SegmentedButton<int>(
                    showSelectedIcon: false,
                    segments: [
                      ButtonSegment(value: 0, label: Text('Describe')),
                      ButtonSegment(value: 1, label: Text('Our menu')),
                    ],
                    selected: {tab},
                    onSelectionChanged: (v) => setSheet(() {
                      tab = v.first;
                      picked = null;
                      servings = 1;
                      estimateError = null;
                      searchCtrl.clear();
                    }),
                  ),
                  const SizedBox(height: 12),
                  body(),
                  const SizedBox(height: 14),
                  FilledButton(
                    onPressed: () {
                      final f = picked;
                      if (f == null) {
                        _showToast(
                          tab == 0
                              ? 'Estimate the meal first'
                              : 'Pick a food from the list',
                          isError: true,
                        );
                        return;
                      }
                      final label = servings > 1
                          ? '${f.label} \u00d7$servings'
                          : f.label;
                      _addFoodLog(
                        name: label,
                        mealType: mealType,
                        kcal: f.kcal * servings,
                        protein: f.protein * servings,
                        carbs: f.carbs * servings,
                        fats: f.fats * servings,
                        dateKey: _selectedDayKey,
                      );
                      Navigator.pop(ctx);
                      _showToast(
                        'Added ${f.label} (+${f.kcal * servings} kcal)',
                      );
                    },
                    child: const Text('Save'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _openLogSleepModal() {
    final ctrl = TextEditingController(
      text: _lastSleepHours?.toStringAsFixed(1) ?? '',
    );
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Log Last Night\'s Sleep'),
        content: TextField(
          controller: ctrl,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
            labelText: 'Total Hours (e.g. 7.5)',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final h = _tryNum(ctrl.text);
              if (h == null || h <= 0 || h > 20) {
                _showToast('Enter hours between 0 and 20', isError: true);
                return;
              }
              _updateToday({'sleepHours': h});
              Navigator.pop(ctx);
              _showToast('Logged ${h.toStringAsFixed(1)} hrs of sleep');
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _openAddStepsModal() {
    final ctrl = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Steps'),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Steps to add',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final n = int.tryParse(ctrl.text.trim());
              if (n == null || n <= 0 || n > 100000) {
                _showToast(
                  'Enter a number of steps between 1 and 100000',
                  isError: true,
                );
                return;
              }
              _updateToday({'steps': _manualSteps + n});
              Navigator.pop(ctx);
              _showToast('Added $n steps');
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _openAddHabitModal() {
    final nameCtrl = TextEditingController();
    final targetCtrl = TextEditingController(text: '15 mins');
    final timeCtrl = TextEditingController(text: '06:00 PM');
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Custom Habit'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Habit Name'),
            ),
            TextField(
              controller: targetCtrl,
              decoration: const InputDecoration(labelText: 'Daily Target'),
            ),
            TextField(
              controller: timeCtrl,
              decoration: const InputDecoration(labelText: 'Reminder Time'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (nameCtrl.text.trim().isEmpty) return;
              if (parseClockTime(timeCtrl.text) == null) {
                _showToast(
                  'Time looks wrong. Use a format like 06:00 PM',
                  isError: true,
                );
                return;
              }
              final ref = ProfileService.instance.newDoc('habits');
              final habit = CustomHabit(
                id: ref.id,
                name: nameCtrl.text.trim(),
                icon: Icons.star_outline,
                target: targetCtrl.text.trim(),
                time: timeCtrl.text.trim(),
              );
              setState(() => _customHabits.add(habit));
              _save(
                () => ProfileService.instance.set(ref, {
                  'name': habit.name,
                  'target': habit.target,
                  'time': habit.time,
                  'reminderOn': true,
                  'createdAt': Timestamp.now(),
                }),
              );
              Navigator.pop(ctx);
              _syncReminders(ask: true);
              _showToast('Custom habit added!');
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _openCart() {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => CartPage(weeklyBudget: _weeklyBudget)),
    );
  }

  void _openWorkoutDetailSheet(WorkoutItem w) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              w.name,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            Text(
              '${w.durationMin} min • ${w.level} • ~${w.calories} kcal',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 14),
            ...w.exercises.map(
              (e) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Icon(
                      Icons.check_circle_outline,
                      size: 17,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      e,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: w.completed
                  ? null
                  : () {
                      w.completed = true;
                      _updateToday({
                        'burned': _burnedCalories + w.calories,
                        'activeMin': _activeMinutes + w.durationMin,
                        'workoutsDone': _workouts
                            .where((x) => x.completed)
                            .map((x) => x.id)
                            .toList(),
                      });
                      Navigator.pop(ctx);
                      _showToast(
                        'Workout completed! +${w.calories} kcal burned.',
                      );
                    },
              icon: const Icon(Icons.check),
              label: Text(
                w.completed
                    ? 'Already Completed'
                    : 'Mark as Completed (+${w.calories} kcal)',
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================================================
  // LANGUAGE, TEST NOTIFICATION, DELETE ACCOUNT
  // ==========================================================================
  void _setLanguage(String code) {
    appLocale.value = localeFromCode(code);
    _saveSetting({'language': code});
  }

  void _openLanguageSheet() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 0, 8, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final lang in const [('en', 'English'), ('ar', 'العربية')])
                ListTile(
                  title: m.Text(
                    lang.$2,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  trailing: appLocale.value.languageCode == lang.$1
                      ? Icon(
                          Icons.check_circle,
                          color: Theme.of(ctx).colorScheme.primary,
                        )
                      : const Icon(Icons.circle_outlined),
                  onTap: () {
                    _setLanguage(lang.$1);
                    Navigator.pop(ctx);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// Shows one notification right now, so you can see that notifications are
  /// allowed on this phone. (Your real reminders are scheduled separately.)
  Future<void> _sendTestNotification() async {
    if (!_isPhone) {
      _showToast(
        'Phone notifications only work in the Android / iPhone app.',
        isError: true,
      );
      return;
    }
    try {
      final ok = await NotificationService.instance.requestPermission();
      if (!ok) {
        _showToast(
          'Allow notifications in your phone settings to get reminders',
          isError: true,
        );
        return;
      }
      await NotificationService.instance.showTest();
      _showToast('Test notification sent');
    } catch (e) {
      debugPrint('Test notification failed: $e');
      _showToast('Could not send the notification.', isError: true);
    }
  }

  Future<void> _openDeleteAccountDialog() async {
    final password = TextEditingController();
    String? error;
    var busy = false;
    var hidden = true;

    final deleted = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text('Delete your account?'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'This permanently deletes your account, profile, health data, cart and orders. This cannot be undone.',
              ),
              const SizedBox(height: 14),
              TextField(
                controller: password,
                obscureText: hidden,
                enabled: !busy,
                decoration: InputDecoration(
                  labelText: tr('Enter your password to confirm'),
                  suffixIcon: IconButton(
                    icon: Icon(
                      hidden ? Icons.visibility_off : Icons.visibility,
                    ),
                    onPressed: () => setLocal(() => hidden = !hidden),
                  ),
                ),
              ),
              if (error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    error!,
                    style: const TextStyle(
                      color: Color(0xFFEF4444),
                      fontSize: 12.5,
                    ),
                  ),
                ),
              if (busy)
                const Padding(
                  padding: EdgeInsets.only(top: 12),
                  child: LinearProgressIndicator(),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: busy ? null : () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFEF4444),
              ),
              onPressed: busy
                  ? null
                  : () async {
                      if (password.text.isEmpty) {
                        setLocal(() => error = 'Enter your password');
                        return;
                      }
                      setLocal(() {
                        busy = true;
                        error = null;
                      });
                      try {
                        await AuthService.instance.deleteAccount(
                          password: password.text,
                        );
                        if (ctx.mounted) Navigator.pop(ctx, true);
                      } on AuthException catch (e) {
                        setLocal(() {
                          busy = false;
                          error = e.message;
                        });
                      } catch (e) {
                        debugPrint('Delete account failed: $e');
                        setLocal(() {
                          busy = false;
                          error = 'Could not delete your account. Check your connection and try again.';
                        });
                      }
                    },
              child: const Text('Delete my account'),
            ),
          ],
        ),
      ),
    );
    password.dispose();

    if (deleted != true || !mounted) return;

    // The account is gone: clear everything that is still on this phone.
    NotificationService.instance.cancelAll().catchError((Object _) {});
    cart.clear();
    favorites.clearLocal();
    orderStore.clear();
    tabIndex.value = 0;
    coachContext = '';
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
      (_) => false,
    );
    messenger.showSnackBar(SnackBar(content: Text('Your account was deleted')));
  }

  void _openPrivacySheet() {
    Widget item(String title, String body) => Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
          ),
          const SizedBox(height: 2),
          Text(body, style: const TextStyle(fontSize: 12.5, height: 1.4)),
        ],
      ),
    );
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Privacy & Data Security',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 12),
              item(
                'Where your data is kept',
                'In your NutriVerse account, under your own user ID. Your profile, weight, measurements, health conditions, medications, health readings, food log, habits, water, sleep, steps and settings.',
              ),
              item(
                'Who can see it',
                'Only you, while signed in to your account. Nothing is shared unless you copy your doctor summary yourself.',
              ),
              item(
                'Diet coach',
                'When you ask the coach a question, your allergies, health conditions, medications, diet preference, goal and activity level are sent with it. Your name and email are not.',
              ),
              item(
                'Step counter',
                'Only your step totals are saved. Your location is not used for steps.',
              ),
              const SizedBox(height: 4),
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.pop(ctx);
                  _deleteHealthData();
                },
                icon: const Icon(
                  Icons.delete_forever_outlined,
                  color: Color(0xFFEF4444),
                ),
                label: const Text(
                  'Delete all my health data',
                  style: TextStyle(color: Color(0xFFEF4444)),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFFEF4444)),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Your account, name and phone number stay. Orders are not deleted.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11.5,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _deleteHealthData() async {
    final ok = await _confirmDestructive(
      'Delete all health data?',
      'This permanently deletes your weight, measurements, conditions, medications, readings, food log, habits, daily records and health settings. This cannot be undone.',
    );
    if (!ok || !mounted) return;
    try {
      await ProfileService.instance.deleteHealthData();
    } catch (e) {
      debugPrint('Delete failed: $e');
      if (mounted) {
        _showToast(
          'Could not delete your data. Check your connection.',
          isError: true,
        );
      }
      return;
    }
    NotificationService.instance.cancelAll().catchError((Object _) {});
    if (!mounted) return;
    setState(() {
      _gender = null;
      _age = null;
      _heightCm = null;
      _weightKg = null;
      _goalWeightKg = null;
      _primaryGoal = 'Maintain';
      _activityLevel = 'Moderate';
      _dietaryPref = 'Standard';
      _weeklyBudget = 1500;
      _stepGoal = 8000;
      _waterGoal = 8;
      _walkWeekIdx = 0;
      _walkDaysChecked = List<bool>.filled(7, false);
      _allergies.clear();
      _pedoDirty = false;
      _mealReminders
        ..['Breakfast'] = {'time': '08:30 AM', 'on': false}
        ..['Lunch'] = {'time': '01:30 PM', 'on': false}
        ..['Dinner'] = {'time': '07:30 PM', 'on': false}
        ..['Snack'] = {'time': '04:30 PM', 'on': false};
    });
    _retryLoad();
    _showToast('Your health data was deleted');
  }

  void _openDoctorReportSheet() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Doctor Health Summary',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                _doctorSummary(),
                style: const TextStyle(fontSize: 13, height: 1.5),
              ),
            ),
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: () {
                Clipboard.setData(ClipboardData(text: _doctorSummary()));
                Navigator.pop(ctx);
                _showToast(
                  'Health summary copied. Paste it into a message to share.',
                );
              },
              icon: const Icon(Icons.copy),
              label: const Text('Copy Summary'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Reads a number typed by the user; accepts "68,5" as well as "68.5".
double? _tryNum(String? v) =>
    double.tryParse((v ?? '').trim().replaceAll(',', '.'));

// ============================================================================
// CUSTOM PAINTERS (PROGRESS RING, WEIGHT LINE CHART, SPARKLINE)
// ============================================================================
class _RingPainter extends CustomPainter {
  final double progress;
  final Color color;
  final Color bgColor;
  final double strokeWidth;

  _RingPainter({
    required this.progress,
    required this.color,
    required this.bgColor,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;

    final bgPaint = Paint()
      ..color = bgColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    final fgPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = strokeWidth;

    canvas.drawCircle(center, radius, bgPaint);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      fgPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) =>
      old.progress != progress || old.color != color;
}

class _LineChartPainter extends CustomPainter {
  final List<double> values;
  final List<String> labels;
  final Color color;
  final Color textColor;

  _LineChartPainter({
    required this.values,
    required this.labels,
    required this.color,
    required this.textColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;
    final minV = values.reduce(math.min) - 0.8;
    final maxV = values.reduce(math.max) + 0.8;
    final range = (maxV - minV).clamp(1.0, 999.0);
    final chartH = size.height - 22;
    final stepX = size.width / (values.length - 1);

    final path = Path();
    final points = <Offset>[];
    for (int i = 0; i < values.length; i++) {
      final x = i * stepX;
      final y = chartH - ((values[i] - minV) / range) * chartH;
      points.add(Offset(x, y));
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    final linePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(path, linePaint);

    final dotPaint = Paint()..color = color;
    for (int i = 0; i < points.length; i++) {
      canvas.drawCircle(points[i], 4, dotPaint);
      if (i == 0 || i == points.length - 1 || i == points.length ~/ 2) {
        final tp = TextPainter(
          text: TextSpan(
            text: labels[i],
            style: TextStyle(fontSize: 10, color: textColor),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(
          canvas,
          Offset(
            (points[i].dx - tp.width / 2).clamp(0, size.width - tp.width),
            size.height - 14,
          ),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _LineChartPainter old) =>
      old.values.length != values.length;
}

class _SparklinePainter extends CustomPainter {
  final List<double> values;
  final Color color;
  _SparklinePainter(this.values, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;
    final minV = values.reduce(math.min);
    final maxV = values.reduce(math.max);
    final range = (maxV - minV) == 0 ? 1.0 : (maxV - minV);
    final stepX = size.width / (values.length - 1);
    final path = Path();
    for (int i = 0; i < values.length; i++) {
      final x = i * stepX;
      final y = size.height - ((values[i] - minV) / range) * size.height;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(covariant _SparklinePainter old) =>
      old.values.length != values.length;
}

/// One food the user can save in the "Add Food" sheet, whichever way it was
/// chosen (AI estimate or NutriVerse menu).
class _FoodChoice {
  const _FoodChoice({
    required this.label,
    required this.serving,
    required this.kcal,
    required this.protein,
    required this.carbs,
    required this.fats,
    this.emoji,
    this.imageUrl,
  });

  final String label;
  final String serving;
  final int kcal;
  final int protein;
  final int carbs;
  final int fats;
  final String? emoji;
  final String? imageUrl;

  factory _FoodChoice.fromProduct(Product p) => _FoodChoice(
    label: p.name,
    serving: '1 serving',
    kcal: p.calories,
    protein: p.protein,
    carbs: p.carbs,
    fats: p.fats,
    imageUrl: p.imageUrl.isEmpty ? null : p.imageUrl,
  );
}
