import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../data/products.dart';
import '../models/models.dart';
import '../state/cart_store.dart';
import '../core/theme/app_theme.dart';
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
  late final List<GlobalKey> _sectionKeys =
      List.generate(_sections.length, (_) => GlobalKey());

  int _activeSectionIdx = 0;

  // --- 1 & 2. User Profile & Personal Data State ---
  String _fullName = 'Sarah Mansour';
  final String _email = 'sarah.mansour@nutriverse.app';
  final String _memberSince = 'March 2024';
  final int _streakDays = 14;
  int _avatarColorIdx = 0;
  final List<Color> _avatarColors = const [
    Color(0xFF396C03),
    Color(0xFF7FA01B),
    Color(0xFFFF8B00),
    Color(0xFFFFD900),
  ];

  String _gender = 'Female';
  int _age = 29;
  double _heightCm = 166;
  bool _useMetricHeight = true;
  double _weightKg = 68.4;
  double _goalWeightKg = 62.0;
  bool _useMetricWeight = true;
  String _primaryGoal = 'Lose weight';
  String _activityLevel = 'Moderate';
  double _weeklyBudget = 1500;
  String _dietaryPref = 'Standard';
  final List<String> _allergies = ['Peanuts', 'Shellfish'];

  final List<WeightEntry> _weightHistory = [
    WeightEntry('Oct 12', 71.2),
    WeightEntry('Oct 20', 70.5),
    WeightEntry('Oct 29', 69.8),
    WeightEntry('Nov 06', 69.1),
    WeightEntry('Nov 15', 68.7),
    WeightEntry('Nov 23', 68.4),
  ];

  final List<BodyMeasurement> _measurements = [
    BodyMeasurement('Nov 20', 76, 92, 99, 26.5),
    BodyMeasurement('Oct 20', 78, 93, 101, 27.8),
  ];

  // --- 3. Health Conditions & Indicators State ---
  final List<HealthCondition> _conditions = [
    HealthCondition(
      name: 'Hypertension',
      since: '2023',
      notes: 'Mild, managed with diet & morning walk',
      nutritionTip: 'Low sodium (<1,500mg/day) & potassium-rich foods prioritized.',
    ),
  ];

  final List<Medication> _medications = [
    Medication(id: 'm1', name: 'Vitamin D3', dose: '2000 IU', time: '09:00 AM'),
    Medication(id: 'm2', name: 'Omega-3 Fish Oil', dose: '1000 mg', time: '02:00 PM'),
    Medication(id: 'm3', name: 'Magnesium Glycinate', dose: '300 mg', time: '10:00 PM'),
  ];

  late final List<HealthIndicator> _indicators = [
    HealthIndicator(
      name: 'Blood Pressure',
      unit: 'mmHg',
      icon: Icons.favorite,
      color: const Color(0xFFFF4A01),
      latestValue: '122/78',
      history: [128, 126, 125, 123, 122],
    ),
    HealthIndicator(
      name: 'Blood Sugar',
      unit: 'mg/dL',
      icon: Icons.water_drop,
      color: const Color(0xFFFF8B00),
      latestValue: '94',
      history: [101, 98, 96, 95, 94],
    ),
    HealthIndicator(
      name: 'Resting HR',
      unit: 'bpm',
      icon: Icons.monitor_heart,
      color: const Color(0xFF7FA01B),
      latestValue: '66',
      history: [70, 69, 68, 67, 66],
    ),
    HealthIndicator(
      name: 'Sleep Avg',
      unit: 'hrs',
      icon: Icons.bedtime,
      color: const Color(0xFFFFD900),
      latestValue: '7.4',
      history: [6.8, 7.1, 7.5, 7.2, 7.4],
    ),
  ];

  // --- 4. Calorie & Nutrition Tracker State ---
  int _selectedDayOffset = 0;
  final List<FoodLogItem> _foodLogs = [
    FoodLogItem(name: 'Greek Yogurt & Berries Bowl', mealType: 'Breakfast', kcal: 340, protein: 24, carbs: 38, fats: 9),
    FoodLogItem(name: 'Grilled Salmon Quinoa Salad', mealType: 'Lunch', kcal: 520, protein: 42, carbs: 44, fats: 18),
    FoodLogItem(name: 'Roasted Almonds & Apple', mealType: 'Snacks', kcal: 210, protein: 6, carbs: 24, fats: 11),
  ];
  final List<int> _weeklyCalories = [1740, 1680, 1820, 1610, 1790, 1650, 1070];

  // --- 5. Habit Tracker State ---
  int _waterGlasses = 5;
  final int _waterGoal = 8;
  final String _sleepBedtime = '11:00 PM';
  final String _sleepWakeTime = '06:45 AM';
  double _lastSleepHours = 7.75;
  final Map<String, Map<String, dynamic>> _mealReminders = {
    'Breakfast': {'time': '08:30 AM', 'on': true},
    'Lunch': {'time': '01:30 PM', 'on': true},
    'Dinner': {'time': '07:30 PM', 'on': true},
    'Snack': {'time': '04:30 PM', 'on': false},
  };
  final List<CustomHabit> _customHabits = [
    CustomHabit(name: '10-Min Morning Stretch', icon: Icons.self_improvement, target: '10 mins', time: '07:15 AM', completedToday: true),
    CustomHabit(name: 'No Screens Before Bed', icon: Icons.phonelink_off, target: '30 mins', time: '10:30 PM', completedToday: false),
  ];
  final List<int> _habitHeatmap = [1, 2, 3, 3, 2, 3, 2, 3, 3, 1, 2, 3, 3, 2];

  // --- 6. Weekly Meal Plan State ---
  int _selectedPlanDayIdx = 0;
  final List<String> _weekDays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  PlanMode _globalPlanMode = PlanMode.restaurant;
  late List<PlannedMeal> _dayMeals;

  // --- 7. Activity Plan State ---
  int _todaySteps = 6420;
  final int _stepGoal = 8500;
  int _burnedCalories = 340;
  int _activeMinutes = 42;
  final List<int> _weeklySteps = [7200, 8600, 6100, 9100, 8400, 10200, 6420];
  int _walkWeekIdx = 2;
  final List<int> _walkPlanTargets = [5000, 7000, 8500, 10000];
  final List<bool> _walkDaysChecked = [true, true, true, false, false, false, false];

  Timer? _walkTimer;
  bool _isWalking = false;
  int _walkSeconds = 0;

  final List<WorkoutItem> _workouts = [
    WorkoutItem(
      name: 'Morning Mobility & Core',
      durationMin: 15,
      level: 'Beginner',
      calories: 110,
      equipmentFree: true,
      exercises: ['Cat-Cow Stretch (60s)', 'Dead Bug (3x12)', 'Glute Bridges (3x15)', 'Forearm Plank (3x30s)'],
    ),
    WorkoutItem(
      name: 'Full-Body Fat Burn HIIT',
      durationMin: 25,
      level: 'Intermediate',
      calories: 245,
      equipmentFree: true,
      exercises: ['Jumping Jacks (45s)', 'Bodyweight Squats (3x15)', 'Incline Push-ups (3x12)', 'Mountain Climbers (3x30s)', 'Reverse Lunges (3x12)'],
    ),
    WorkoutItem(
      name: 'Evening Stress-Relief Yoga',
      durationMin: 20,
      level: 'All Levels',
      calories: 85,
      equipmentFree: true,
      exercises: ['Child\'s Pose (90s)', 'Downward Dog (60s)', 'Seated Forward Fold (60s)', 'Supine Twist (60s/side)'],
    ),
  ];

  // --- 8. Settings State ---
  bool _notificationsEnabled = true;
  bool _smartwatchConnected = true;
  String _language = 'English';

  @override
  void initState() {
    super.initState();
    _dayMeals = _buildMealsForMode(_globalPlanMode);
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _walkTimer?.cancel();
    _scrollController.dispose();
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
  double get _bmi {
    final hMeters = _heightCm / 100.0;
    return _weightKg / (hMeters * hMeters);
  }

  String get _bmiCategory {
    if (_bmi < 18.5) return 'Underweight';
    if (_bmi < 25) return 'Healthy';
    if (_bmi < 30) return 'Overweight';
    return 'Obese';
  }

  Color get _bmiColor {
    if (_bmi < 18.5) return const Color(0xFFFFD900);
    if (_bmi < 25) return const Color(0xFF7FA01B);
    if (_bmi < 30) return const Color(0xFFFF8B00);
    return const Color(0xFFFF4A01);
  }

  double get _bmr {
    final base = (10 * _weightKg) + (6.25 * _heightCm) - (5 * _age);
    return _gender == 'Male' ? base + 5 : base - 161;
  }

  int get _dailyCalorieTarget {
    const multipliers = {
      'Sedentary': 1.2,
      'Light': 1.375,
      'Moderate': 1.55,
      'Active': 1.725,
      'Very active': 1.9,
    };
    double tdee = _bmr * (multipliers[_activityLevel] ?? 1.55);
    if (_primaryGoal == 'Lose weight') tdee -= 400;
    if (_primaryGoal == 'Gain muscle') tdee += 300;
    return tdee.round().clamp(1200, 4000);
  }

  int get _consumedCalories => _foodLogs.fold(0, (s, e) => s + e.kcal);
  int get _consumedProtein => _foodLogs.fold(0, (s, e) => s + e.protein);
  int get _consumedCarbs => _foodLogs.fold(0, (s, e) => s + e.carbs);
  int get _consumedFats => _foodLogs.fold(0, (s, e) => s + e.fats);

  int get _targetProtein => ((_dailyCalorieTarget * 0.30) / 4).round();
  int get _targetCarbs => ((_dailyCalorieTarget * 0.40) / 4).round();
  int get _targetFats => ((_dailyCalorieTarget * 0.30) / 9).round();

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
        backgroundColor: isError ? const Color(0xFFDC2626) : const Color(0xFF264A02),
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
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFFEF4444)),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
    return res ?? false;
  }

  // ==========================================================================
  // MEAL PLAN GENERATOR
  // ==========================================================================
  List<PlannedMeal> _buildMealsForMode(PlanMode mode) {

    switch (mode) {
      case PlanMode.restaurant:
        final meals = products.where((p) => p.categoryId == 'healthy_meals').toList();
        final snacks = products.where((p) => p.categoryId == 'healthy_snacks').toList();
        PlannedMeal from(String slot, Product p) => PlannedMeal(slot: slot, mode: mode, title: p.name, subtitle: p.description, kcal: p.calories, protein: p.protein, carbs: p.carbs, fats: p.fats, price: p.price, productId: p.id);
        final d = _selectedPlanDayIdx * 3;
        return [
          from('Breakfast', meals[d % meals.length]),
          from('Lunch', meals[(d + 1) % meals.length]),
          from('Dinner', meals[(d + 2) % meals.length]),
          from('Snack', snacks[_selectedPlanDayIdx % snacks.length]),
        ];
      case PlanMode.supermarket:
        return [
          PlannedMeal(slot: 'Breakfast', mode: mode, title: 'Rolled Oats, Eggs & Spinach', subtitle: '500g Oats, 6 Eggs, Baby Spinach', kcal: 400, protein: 24, carbs: 42, fats: 14, price: 0),
          PlannedMeal(slot: 'Lunch', mode: mode, title: 'Chicken Breast & Sweet Potato', subtitle: '250g Chicken, 1 Sweet Potato, Kale', kcal: 540, protein: 48, carbs: 50, fats: 12, price: 0),
          PlannedMeal(slot: 'Dinner', mode: mode, title: 'Salmon Fillet & Asparagus Pack', subtitle: '180g Salmon, Asparagus, Olive Oil', kcal: 510, protein: 38, carbs: 22, fats: 26, price: 0),
          PlannedMeal(slot: 'Snack', mode: mode, title: 'Greek Yogurt & Raw Walnuts', subtitle: '170g Yogurt, 25g Walnuts', kcal: 220, protein: 15, carbs: 14, fats: 12, price: 0),
        ];
      case PlanMode.cookOwn:
        return [
          PlannedMeal(slot: 'Breakfast', mode: mode, title: 'Spinach Feta Egg Omelette', subtitle: 'From Recipes • 12 min prep', kcal: 380, protein: 28, carbs: 16, fats: 22, price: 0),
          PlannedMeal(slot: 'Lunch', mode: mode, title: 'Mediterranean Chickpea Bowl', subtitle: 'From Recipes • 20 min prep', kcal: 530, protein: 26, carbs: 64, fats: 17, price: 0),
          PlannedMeal(slot: 'Dinner', mode: mode, title: 'Garlic Herb Turkey Meatballs', subtitle: 'From Recipes • 25 min prep', kcal: 480, protein: 42, carbs: 34, fats: 16, price: 0),
          PlannedMeal(slot: 'Snack', mode: mode, title: 'Cottage Cheese & Cucumber', subtitle: 'From Recipes • 5 min prep', kcal: 190, protein: 18, carbs: 12, fats: 6, price: 0),
        ];
      case PlanMode.general:
        return [
          PlannedMeal(slot: 'Breakfast', mode: mode, title: '30% Protein • 40% Carbs • 30% Fats', subtitle: 'Eggs or Greek yogurt + oats/whole grain + berries', kcal: 420, protein: 31, carbs: 42, fats: 14, price: 0),
          PlannedMeal(slot: 'Lunch', mode: mode, title: '35% Protein • 40% Carbs • 25% Fats', subtitle: 'Lean poultry/fish + quinoa/brown rice + leafy greens', kcal: 560, protein: 49, carbs: 56, fats: 15, price: 0),
          PlannedMeal(slot: 'Dinner', mode: mode, title: '35% Protein • 30% Carbs • 35% Fats', subtitle: 'Grilled fish/tofu + roasted non-starchy veggies + olive oil', kcal: 480, protein: 42, carbs: 36, fats: 18, price: 0),
          PlannedMeal(slot: 'Snack', mode: mode, title: 'High-Fiber & Protein Bite', subtitle: 'Handful of nuts + fruit or low-fat cheese', kcal: 210, protein: 12, carbs: 20, fats: 9, price: 0),
        ];
    }
  }

  // Sent to the diet coach with each question. No name or email.
  String get _coachContext => 'Allergies: ${_allergies.join(', ')}. '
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
                gradient: LinearGradient(colors: [cs.primary, const Color(0xFF396C03)]),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.eco, color: Colors.white, size: 18),
            ),
            const SizedBox(width: 10),
            const Text('NutriVerse', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 19)),
          ],
        ),
        actions: [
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
          IconButton(
            tooltip: 'Toggle Theme',
            icon: Icon(isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
            onPressed: () => widget.onToggleDarkMode(!isDark),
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
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: active ? cs.primary : (isDark ? const Color(0xFF173319) : Colors.white),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: active ? cs.primary : cs.outlineVariant),
                    ),
                    child: Center(
                      child: Text(
                        _sections[i],
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: active ? (isDark ? const Color(0xFF0E2110) : Colors.white) : cs.onSurfaceVariant,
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
                KeyedSubtree(key: _sectionKeys[0], child: _buildProfileHeader(cs)),
                const SizedBox(height: 20),
                KeyedSubtree(key: _sectionKeys[1], child: _buildPersonalDataSection(cs)),
                const SizedBox(height: 20),
                KeyedSubtree(key: _sectionKeys[2], child: _buildHealthSection(cs)),
                const SizedBox(height: 20),
                KeyedSubtree(key: _sectionKeys[3], child: _buildCalorieSection(cs)),
                const SizedBox(height: 20),
                KeyedSubtree(key: _sectionKeys[4], child: _buildHabitSection(cs)),
                const SizedBox(height: 20),
                KeyedSubtree(key: _sectionKeys[5], child: _buildMealPlanSection(cs)),
                const SizedBox(height: 20),
                KeyedSubtree(key: _sectionKeys[6], child: _buildActivitySection(cs)),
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
    final initials = _fullName.trim().split(RegExp(r'\s+')).map((e) => e[0]).take(2).join().toUpperCase();
    Widget stat(String value, String label) => Expanded(
          child: Column(children: [
            FittedBox(child: Text(value, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900))),
            Text(label, style: const TextStyle(color: Colors.white70, fontSize: 11)),
          ]),
        );
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Citrus.leaf, Citrus.deepLeaf]),
        boxShadow: [BoxShadow(color: Citrus.leaf.withAlpha(90), blurRadius: 30, offset: const Offset(0, 14))],
      ),
      child: Column(children: [
        Row(children: [
          GestureDetector(
            onTap: () => setState(() => _avatarColorIdx = (_avatarColorIdx + 1) % _avatarColors.length),
            child: CircleAvatar(
              radius: 30,
              backgroundColor: _avatarColors[_avatarColorIdx],
              child: Text(initials, style: const TextStyle(color: Citrus.ink, fontSize: 20, fontWeight: FontWeight.w900)),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(_fullName, style: const TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.w900)),
              Text('$_streakDays-day streak, member since $_memberSince', style: const TextStyle(color: Citrus.lemon, fontSize: 12)),
              Text(_email, style: const TextStyle(color: Colors.white70, fontSize: 12)),
            ]),
          ),
          IconButton(tooltip: 'Edit profile', onPressed: _openEditPersonalDataSheet, icon: const Icon(Icons.edit_outlined, color: Colors.white)),
        ]),
        const SizedBox(height: 20),
        SizedBox(
          width: 170,
          height: 170,
          child: CustomPaint(
            painter: _RingPainter(progress: (_consumedCalories / _dailyCalorieTarget).clamp(0.0, 1.0), color: Citrus.lemon, bgColor: Colors.white24, strokeWidth: 16),
            child: Center(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Text('${math.max(0, _dailyCalorieTarget - _consumedCalories)}', style: const TextStyle(color: Colors.white, fontSize: 38, fontWeight: FontWeight.w900)),
                const Text('kcal left today', style: TextStyle(color: Colors.white70, fontSize: 12)),
              ]),
            ),
          ),
        ),
        const SizedBox(height: 20),
        Row(children: [
          stat(_formatWeight(_weightKg), 'Current'),
          stat(_formatWeight(_goalWeightKg), 'Goal'),
          stat(_bmi.toStringAsFixed(1), 'BMI, $_bmiCategory'),
        ]),
      ]),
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
                    _infoPill('Gender', _gender),
                    _infoPill('Age', '$_age yrs'),
                    _infoPill('Height', _formatHeight(_heightCm)),
                    _infoPill('Goal', _primaryGoal),
                    _infoPill('Activity', _activityLevel),
                    _infoPill('Diet', _dietaryPref),
                    _infoPill('Budget', '${_weeklyBudget.round()} EGP/wk'),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: _metricBox('BMR (Rest)', '${_bmr.round()} kcal', cs.primary)),
                    const SizedBox(width: 10),
                    Expanded(child: _metricBox('Daily Target', '$_dailyCalorieTarget kcal', const Color(0xFFFF8B00))),
                  ],
                ),
                if (_allergies.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text('Allergies & Dislikes', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: cs.onSurfaceVariant)),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: _allergies.map((a) => Chip(
                      label: Text(a, style: const TextStyle(fontSize: 12)),
                      visualDensity: VisualDensity.compact,
                      backgroundColor: const Color(0xFFFF4A01).withAlpha(32),
                      side: BorderSide.none,
                    )).toList(),
                  ),
                ],
                const Divider(height: 28),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Weight Progress', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                    TextButton.icon(
                      onPressed: _openAddWeightModal,
                      icon: const Icon(Icons.add, size: 16),
                      label: const Text('Add entry'),
                    ),
                  ],
                ),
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
                const Divider(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Body Measurements', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                    TextButton.icon(
                      onPressed: _openAddMeasurementModal,
                      icon: const Icon(Icons.straighten, size: 16),
                      label: const Text('Log'),
                    ),
                  ],
                ),
                ..._measurements.take(2).map((m) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(m.date, style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
                      Text(
                        'Waist ${m.waist.round()}cm • Chest ${m.chest.round()}cm • Hips ${m.hips.round()}cm • Fat ${m.bodyFat}%',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                )),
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
          style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurface),
          children: [
            TextSpan(text: '$k: ', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
            TextSpan(text: v, style: const TextStyle(fontWeight: FontWeight.w700)),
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
          Text(label, style: TextStyle(fontSize: 11.5, color: Theme.of(context).colorScheme.onSurfaceVariant)),
          const SizedBox(height: 2),
          Text(val, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: color)),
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
                  Text('No health conditions recorded.', style: TextStyle(color: cs.onSurfaceVariant))
                else ...[
                  ..._conditions.map((c) => Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: cs.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.medical_information_outlined, color: cs.primary, size: 20),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('${c.name} (since ${c.since})', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
                              if (c.notes.isNotEmpty) Text(c.notes, style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, size: 18),
                          onPressed: () async {
                            if (await _confirmDestructive('Remove Condition?', 'Remove "${c.name}" from your profile?')) {
                              setState(() {
                                _conditions.remove(c);
                                _dayMeals = _buildMealsForMode(_globalPlanMode);
                              });
                              _showToast('Condition removed');
                            }
                          },
                        ),
                      ],
                    ),
                  )),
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
                            Icon(Icons.auto_awesome, size: 16, color: cs.primary),
                            const SizedBox(width: 6),
                            const Expanded(
                              child: Text('Nutrition tip for your condition', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(_conditions.map((e) => e.nutritionTip).join(' '), style: const TextStyle(fontSize: 12)),
                        const SizedBox(height: 6),
                        Text(
                          'This is not medical advice. Consult your doctor.',
                          style: TextStyle(fontSize: 11, fontStyle: FontStyle.italic, color: cs.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                ],
                const Divider(height: 26),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Medications (linked to Habits)', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                    TextButton.icon(onPressed: _openAddMedModal, icon: const Icon(Icons.add, size: 16), label: const Text('Add')),
                  ],
                ),
                ..._medications.map((m) => ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.medication_outlined, color: cs.primary),
                  title: Text('${m.name} • ${m.dose}', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5)),
                  subtitle: Text('Daily at ${m.time}', style: const TextStyle(fontSize: 12)),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline, size: 18),
                    onPressed: () async {
                      if (await _confirmDestructive('Delete Medication?', 'Remove ${m.name}?')) {
                        setState(() => _medications.remove(m));
                        _showToast('Medication removed');
                      }
                    },
                  ),
                )),
                const Divider(height: 24),
                const Text('Health Indicators', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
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
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(color: ind.color.withAlpha(45), borderRadius: BorderRadius.circular(8)),
                                  child: Text('+ Add', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: ind.color)),
                                ),
                              ),
                            ],
                          ),
                          const Spacer(),
                          Text('${ind.latestValue} ${ind.unit}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                          Text(ind.name, style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant)),
                          const SizedBox(height: 4),
                          SizedBox(
                            height: 18,
                            width: double.infinity,
                            child: CustomPaint(painter: _SparklinePainter(ind.history, ind.color)),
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
    final remaining = (_dailyCalorieTarget - _consumedCalories).clamp(0, 9999);
    final progress = (_consumedCalories / _dailyCalorieTarget).clamp(0.0, 1.0);
    final dateLabel = _selectedDayOffset == 0
        ? 'Today'
        : (_selectedDayOffset == -1 ? 'Yesterday' : '${_selectedDayOffset.abs()} days ago');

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
                      onPressed: () => setState(() => _selectedDayOffset--),
                    ),
                    Text(dateLabel, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                    IconButton(
                      icon: const Icon(Icons.chevron_right),
                      onPressed: _selectedDayOffset < 0 ? () => setState(() => _selectedDayOffset++) : null,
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
                            Text('$remaining', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
                            Text('kcal left', style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
                            const SizedBox(height: 4),
                            Text('$_consumedCalories / $_dailyCalorieTarget', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: cs.primary)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(child: _macroBar('Protein', _consumedProtein, _targetProtein, const Color(0xFF7FA01B))),
                    const SizedBox(width: 10),
                    Expanded(child: _macroBar('Carbs', _consumedCarbs, _targetCarbs, const Color(0xFFFF8B00))),
                    const SizedBox(width: 10),
                    Expanded(child: _macroBar('Fats', _consumedFats, _targetFats, const Color(0xFFFF4A01))),
                  ],
                ),
                const Divider(height: 28),
                ...['Breakfast', 'Lunch', 'Dinner', 'Snacks'].map((mealType) {
                  final items = _foodLogs.where((f) => f.mealType == mealType).toList();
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
                                Text(mealType, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                                Text('$mealKcal kcal • ${items.length} item(s)', style: TextStyle(fontSize: 11.5, color: cs.onSurfaceVariant)),
                              ],
                            ),
                            FilledButton.tonalIcon(
                              onPressed: () => _openAddFoodSheet(mealType),
                              icon: const Icon(Icons.add, size: 16),
                              label: const Text('Add'),
                              style: FilledButton.styleFrom(visualDensity: VisualDensity.compact),
                            ),
                          ],
                        ),
                        if (items.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          ...items.map((item) => Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(child: Text('• ${item.name}', style: const TextStyle(fontSize: 12.5), overflow: TextOverflow.ellipsis)),
                              Text('${item.kcal} kcal', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: cs.onSurfaceVariant)),
                              IconButton(
                                icon: const Icon(Icons.close, size: 15),
                                visualDensity: VisualDensity.compact,
                                onPressed: () => setState(() => _foodLogs.remove(item)),
                              ),
                            ],
                          )),
                        ],
                      ],
                    ),
                  );
                }),
                const SizedBox(height: 8),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text('Weekly Calories', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
                ),
                const SizedBox(height: 10),
                _buildWeeklyBarChart(
                  values: [..._weeklyCalories.take(6), _consumedCalories],
                  maxVal: 2400,
                  color: cs.primary,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _macroBar(String label, int val, int target, Color color) {
    final pct = (val / target).clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
            Text('${(pct * 100).round()}%', style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w700)),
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
        Text('${val}g / ${target}g', style: TextStyle(fontSize: 11, color: Theme.of(context).colorScheme.onSurfaceVariant)),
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
                          border: Border.all(color: const Color(0xFF38BDF8), width: 2),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 350),
                            height: 50 * waterPct,
                            decoration: BoxDecoration(
                              color: const Color(0xFF38BDF8).withAlpha(180),
                              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(8)),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Water Intake', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5)),
                            Text('$_waterGlasses / $_waterGoal glasses (${_waterGlasses * 250} ml)', style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
                          ],
                        ),
                      ),
                      IconButton.filledTonal(
                        onPressed: _waterGlasses > 0 ? () => setState(() => _waterGlasses--) : null,
                        icon: const Icon(Icons.remove, size: 18),
                      ),
                      const SizedBox(width: 6),
                      IconButton.filled(
                        onPressed: () {
                          setState(() => _waterGlasses++);
                          if (_waterGlasses == _waterGoal) _showToast('Daily hydration goal reached!');
                        },
                        icon: const Icon(Icons.add, size: 18),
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
                      const Icon(Icons.bedtime, color: Color(0xFFFFD900), size: 26),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Sleep • ${_lastSleepHours.toStringAsFixed(1)} hrs', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                            Text('Bed $_sleepBedtime • Wake $_sleepWakeTime', style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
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
                const Text('Medications & Supplements', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
                const SizedBox(height: 6),
                ..._medications.map((m) => CheckboxListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  value: m.takenToday,
                  onChanged: (v) {
                    setState(() => m.takenToday = v ?? false);
                    if (m.takenToday) _showToast('${m.name} marked as taken!');
                  },
                  title: Text(
                    '${m.name} (${m.dose})',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13.5,
                      decoration: m.takenToday ? TextDecoration.lineThrough : null,
                      color: m.takenToday ? cs.onSurfaceVariant : null,
                    ),
                  ),
                  subtitle: Text('Reminder: ${m.time}', style: const TextStyle(fontSize: 11.5)),
                  secondary: Switch(
                    value: m.reminderOn,
                    onChanged: (v) => setState(() => m.reminderOn = v),
                  ),
                )),
                const Divider(height: 22),
                const Text('Meal Reminders', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _mealReminders.entries.map((entry) {
                    final on = entry.value['on'] as bool;
                    return FilterChip(
                      selected: on,
                      label: Text('${entry.key} • ${entry.value['time']}', style: const TextStyle(fontSize: 12)),
                      onSelected: (v) => setState(() => entry.value['on'] = v),
                    );
                  }).toList(),
                ),
                if (_customHabits.isNotEmpty) ...[
                  const Divider(height: 22),
                  const Text('Custom Habits', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
                  ..._customHabits.map((h) => ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(h.icon, color: cs.primary),
                    title: Text(
                      h.name,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        decoration: h.completedToday ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    subtitle: Text('${h.target} • ${h.time}', style: const TextStyle(fontSize: 11.5)),
                    trailing: IconButton(
                      icon: Icon(h.completedToday ? Icons.check_circle : Icons.radio_button_unchecked, color: cs.primary),
                      onPressed: () => setState(() => h.completedToday = !h.completedToday),
                    ),
                  )),
                ],
                const Divider(height: 22),
                const Text('14-Day Consistency Heatmap', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: _habitHeatmap.map((lvl) {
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
    final plannedKcal = _dayMeals.where((m) => !m.skipped).fold(0, (s, m) => s + m.kcal);
    final totalCost = _dayMeals.where((m) => !m.skipped).fold(0.0, (s, m) => s + m.price);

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
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                        decoration: BoxDecoration(
                          color: sel ? cs.primary : cs.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          _weekDays[i],
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: sel ? (widget.isDarkMode ? const Color(0xFF0E2110) : Colors.white) : cs.onSurface,
                          ),
                        ),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 14),
                const Text('Plan Mode (All Meals)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: PlanMode.values.map((m) {
                    final sel = _globalPlanMode == m;
                    return ChoiceChip(
                      selected: sel,
                      label: Text(_modeLabel(m), style: const TextStyle(fontSize: 11.5)),
                      onSelected: (_) => setState(() {
                        _globalPlanMode = m;
                        _dayMeals = _buildMealsForMode(m);
                      }),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: cs.primary.withAlpha(28),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Planned: $plannedKcal / $_dailyCalorieTarget kcal', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                      if (totalCost > 0)
                        Text('${totalCost.round()} EGP/day', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: cs.primary)),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                ..._dayMeals.map((meal) => Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: meal.skipped ? cs.surfaceContainerHighest.withAlpha(110) : cs.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(14),
                    border: meal.eaten ? Border.all(color: cs.primary, width: 1.5) : null,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Text(meal.slot, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                decoration: BoxDecoration(color: cs.primary.withAlpha(35), borderRadius: BorderRadius.circular(8)),
                                child: Text(_modeLabel(meal.mode), style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: cs.primary)),
                              ),
                            ],
                          ),
                          Text('${meal.kcal} kcal', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5)),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        meal.title,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          decoration: meal.skipped ? TextDecoration.lineThrough : null,
                        ),
                      ),
                      Text(meal.subtitle, style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
                      const SizedBox(height: 4),
                      Text('P: ${meal.protein}g • C: ${meal.carbs}g • F: ${meal.fats}g ${meal.price > 0 ? "• ${meal.price.round()} EGP" : ""}',
                          style: TextStyle(fontSize: 11.5, color: cs.onSurfaceVariant)),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          if (meal.productId != null)
                            FilledButton.tonalIcon(
                              onPressed: () => _addToCart(meal),
                              icon: const Icon(Icons.add_shopping_cart, size: 15),
                              label: Text('Add to cart', style: const TextStyle(fontSize: 11.5)),
                              style: FilledButton.styleFrom(visualDensity: VisualDensity.compact),
                            ),
                          if (meal.mode == PlanMode.cookOwn)
                            OutlinedButton.icon(
                              onPressed: () => _showToast('Opening "${meal.title}" in Recipes page'),
                              icon: const Icon(Icons.menu_book, size: 14),
                              label: const Text('View recipe', style: TextStyle(fontSize: 11.5)),
                              style: OutlinedButton.styleFrom(visualDensity: VisualDensity.compact),
                            ),
                          OutlinedButton(
                            onPressed: meal.eaten
                                ? null
                                : () {
                                    setState(() {
                                      meal.eaten = true;
                                      meal.skipped = false;
                                      _foodLogs.add(FoodLogItem(
                                        name: meal.title,
                                        mealType: meal.slot == 'Snack' ? 'Snacks' : meal.slot,
                                        kcal: meal.kcal,
                                        protein: meal.protein,
                                        carbs: meal.carbs,
                                        fats: meal.fats,
                                      ));
                                    });
                                    _showToast('${meal.title} logged to Calories!');
                                  },
                            style: OutlinedButton.styleFrom(visualDensity: VisualDensity.compact),
                            child: Text(meal.eaten ? 'Eaten ✓' : 'Mark Eaten', style: const TextStyle(fontSize: 11.5)),
                          ),
                          TextButton(
                            onPressed: () {
                              final next = PlanMode.values[(meal.mode.index + 1) % PlanMode.values.length];
                              setState(() {
                                final fresh = _buildMealsForMode(next).firstWhere((e) => e.slot == meal.slot);
                                meal.mode = next;
                                meal.title = fresh.title;
                                meal.subtitle = fresh.subtitle;
                                meal.price = fresh.price;
                                meal.productId = fresh.productId;
                                meal.kcal = fresh.kcal;
                                meal.protein = fresh.protein;
                                meal.carbs = fresh.carbs;
                                meal.fats = fresh.fats;
                              });
                            },
                            style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
                            child: const Text('Mode', style: TextStyle(fontSize: 11.5)),
                          ),
                          TextButton(
                            onPressed: () => setState(() => meal.skipped = !meal.skipped),
                            style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
                            child: Text(meal.skipped ? 'Undo' : 'Skip', style: const TextStyle(fontSize: 11.5)),
                          ),
                        ],
                      ),
                    ],
                  ),
                )),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () {
                          for (final m in _dayMeals.where((e) => !e.skipped && e.price > 0)) {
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
        return 'Supermarket';
      case PlanMode.cookOwn:
        return 'Cook Own';
      case PlanMode.general:
        return 'General Plan';
    }
  }

  void _addToCart(PlannedMeal meal, {bool silent = false}) {
    final matches = products.where((p) => p.id == meal.productId);
    if (matches.isEmpty) return;
    final added = cart.add(matches.first);
    if (!silent) _showToast(added ? 'Added "${meal.title}" to cart' : 'No more stock available', isError: !added);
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
                              Text('$_todaySteps', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                              Text('/ $_stepGoal', style: TextStyle(fontSize: 10, color: cs.onSurfaceVariant)),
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
                          const Text('Today\'s Activity', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                          const SizedBox(height: 6),
                          Text('Burned: $_burnedCalories kcal • $_activeMinutes min', style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                          Text('Distance: $distanceKm km', style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(color: cs.primary.withAlpha(28), borderRadius: BorderRadius.circular(10)),
                            child: Text('Net Calories: $netCalories kcal (Eaten - Burned)', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: cs.primary)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _buildWeeklyBarChart(
                  values: [..._weeklySteps.take(6), _todaySteps],
                  maxVal: 12000,
                  color: const Color(0xFFFF8B00),
                ),
                const Divider(height: 26),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('4-Week Walking Plan', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                    DropdownButton<int>(
                      value: _walkWeekIdx,
                      underline: const SizedBox(),
                      items: List.generate(4, (i) => DropdownMenuItem(value: i, child: Text('Week ${i + 1}: ${_walkPlanTargets[i]}', style: const TextStyle(fontSize: 12.5)))),
                      onChanged: (v) => setState(() => _walkWeekIdx = v ?? 0),
                    ),
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(7, (i) => InkWell(
                    onTap: () => setState(() => _walkDaysChecked[i] = !_walkDaysChecked[i]),
                    child: Column(
                      children: [
                        Text(_weekDays[i][0], style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant)),
                        const SizedBox(height: 4),
                        Icon(
                          _walkDaysChecked[i] ? Icons.check_circle : Icons.radio_button_unchecked,
                          color: _walkDaysChecked[i] ? cs.primary : cs.outline,
                          size: 22,
                        ),
                      ],
                    ),
                  )),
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
                            const Text('Live Walk Tracker', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
                            const SizedBox(height: 2),
                            Text(
                              '${(_walkSeconds ~/ 60).toString().padLeft(2, '0')}:${(_walkSeconds % 60).toString().padLeft(2, '0')} • +${(_walkSeconds * 1.7).round()} steps • +${(_walkSeconds * 0.08).round()} kcal',
                              style: TextStyle(fontSize: 12, color: cs.primary, fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                      ),
                      FilledButton.icon(
                        onPressed: _toggleWalkTimer,
                        icon: Icon(_isWalking ? Icons.pause : Icons.play_arrow, size: 18),
                        label: Text(_isWalking ? 'Pause' : 'Start Walk'),
                      ),
                      if (_walkSeconds > 0) ...[
                        const SizedBox(width: 6),
                        IconButton(
                          tooltip: 'Finish & Save Walk',
                          onPressed: _stopAndSaveWalk,
                          icon: const Icon(Icons.stop_circle, color: Color(0xFFEF4444)),
                        ),
                      ],
                    ],
                  ),
                ),
                const Divider(height: 26),
                const Text('Home Workouts', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                const SizedBox(height: 8),
                ..._workouts.map((w) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    tileColor: cs.surfaceContainerHighest,
                    leading: CircleAvatar(
                      backgroundColor: w.completed ? cs.primary.withAlpha(45) : cs.primary.withAlpha(25),
                      child: Icon(w.completed ? Icons.check : Icons.fitness_center, color: cs.primary, size: 20),
                    ),
                    title: Text(w.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
                    subtitle: Text('${w.durationMin} min • ${w.level} • ${w.calories} kcal • No Equipment', style: const TextStyle(fontSize: 11.5)),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _openWorkoutDetailSheet(w),
                  ),
                )),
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
    final addedSteps = (_walkSeconds * 1.7).round();
    final addedKcal = (_walkSeconds * 0.08).round().clamp(1, 500);
    setState(() {
      _todaySteps += addedSteps;
      _burnedCalories += addedKcal;
      _activeMinutes += (_walkSeconds / 60).ceil();
      _isWalking = false;
      _walkSeconds = 0;
    });
    _showToast('Walk saved! +$addedSteps steps, +$addedKcal kcal burned.');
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
                title: const Text('Notifications & Reminders', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                value: _notificationsEnabled,
                onChanged: (v) {
                  setState(() => _notificationsEnabled = v);
                  _showToast(v ? 'Notifications enabled' : 'Notifications paused');
                },
              ),
              SwitchListTile(
                secondary: const Icon(Icons.dark_mode_outlined),
                title: const Text('Dark Mode', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                value: widget.isDarkMode,
                onChanged: widget.onToggleDarkMode,
              ),
              ListTile(
                leading: const Icon(Icons.straighten),
                title: const Text('Units', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                trailing: Text(_useMetricWeight ? 'Metric (kg/cm)' : 'Imperial (lb/ft)', style: TextStyle(color: cs.primary, fontWeight: FontWeight.w700)),
                onTap: () {
                  setState(() {
                    _useMetricWeight = !_useMetricWeight;
                    _useMetricHeight = !_useMetricHeight;
                  });
                  _showToast('Switched to ${_useMetricWeight ? "Metric" : "Imperial"} units');
                },
              ),
              ListTile(
                leading: const Icon(Icons.language),
                title: const Text('Language', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                trailing: Text(_language, style: TextStyle(color: cs.primary, fontWeight: FontWeight.w700)),
                onTap: () {
                  setState(() => _language = _language == 'English' ? 'العربية' : 'English');
                  _showToast('Language preference set to $_language');
                },
              ),
              SwitchListTile(
                secondary: const Icon(Icons.watch_outlined),
                title: const Text('Smartwatch Sync (Apple/WearOS)', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                value: _smartwatchConnected,
                onChanged: (v) {
                  setState(() => _smartwatchConnected = v);
                  _showToast(v ? 'Smartwatch connected & syncing' : 'Smartwatch disconnected');
                },
              ),
              ListTile(
                leading: Icon(Icons.share_outlined, color: cs.primary),
                title: const Text('Share Progress with My Doctor', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                trailing: const Icon(Icons.chevron_right),
                onTap: _openDoctorReportSheet,
              ),
              ListTile(
                leading: const Icon(Icons.privacy_tip_outlined),
                title: const Text('Privacy & Data Security', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _showToast('All health data is encrypted locally on your device'),
              ),
              ListTile(
                leading: const Icon(Icons.logout, color: Color(0xFFFF4A01)),
                title: const Text('Log Out', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFFFF4A01))),
                onTap: () async {
                  if (await _confirmDestructive('Log Out?', 'Are you sure you want to log out of NutriVerse?')) {
                    _showToast('Logged out safely');
                  }
                },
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
  Widget _sectionHeader(String title, IconData icon, {String? actionLabel, VoidCallback? onAction}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(color: Citrus.tangerine.withAlpha(40), borderRadius: BorderRadius.circular(12)),
                child: Icon(icon, size: 18, color: Citrus.tangerine),
              ),
              const SizedBox(width: 8),
              Text(title, style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800)),
            ],
          ),
          if (actionLabel != null && onAction != null)
            TextButton(onPressed: onAction, child: Text(actionLabel)),
        ],
      ),
    );
  }

  Widget _buildWeeklyBarChart({required List<int> values, required int maxVal, required Color color}) {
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
              Text(_weekDays[i], style: TextStyle(fontSize: 11, fontWeight: isToday ? FontWeight.w800 : FontWeight.w500)),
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
    final ageCtrl = TextEditingController(text: '$_age');
    final heightCtrl = TextEditingController(text: '${_heightCm.round()}');
    final weightCtrl = TextEditingController(text: _weightKg.toStringAsFixed(1));
    final goalWeightCtrl = TextEditingController(text: _goalWeightKg.toStringAsFixed(1));
    final budgetCtrl = TextEditingController(text: '${_weeklyBudget.round()}');

    String gender = _gender;
    String goal = _primaryGoal;
    String activity = _activityLevel;
    String diet = _dietaryPref;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(20, 0, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
        child: StatefulBuilder(
          builder: (ctx, setSheetState) => SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('Edit Personal Data', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(labelText: 'Full Name', border: OutlineInputBorder()),
                    validator: (v) => (v == null || v.trim().length < 2) ? 'Enter a valid name' : null,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: gender,
                          decoration: const InputDecoration(labelText: 'Gender', border: OutlineInputBorder()),
                          items: ['Female', 'Male'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                          onChanged: (v) => setSheetState(() => gender = v!),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextFormField(
                          controller: ageCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'Age', border: OutlineInputBorder()),
                          validator: (v) {
                            final n = int.tryParse(v ?? '');
                            return (n == null || n < 12 || n > 110) ? '12-110' : null;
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
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'Height (cm)', border: OutlineInputBorder()),
                          validator: (v) {
                            final n = double.tryParse(v ?? '');
                            return (n == null || n < 100 || n > 240) ? 'Invalid' : null;
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextFormField(
                          controller: weightCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'Weight (kg)', border: OutlineInputBorder()),
                          validator: (v) {
                            final n = double.tryParse(v ?? '');
                            return (n == null || n < 30 || n > 250) ? 'Invalid' : null;
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextFormField(
                          controller: goalWeightCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'Goal (kg)', border: OutlineInputBorder()),
                          validator: (v) {
                            final n = double.tryParse(v ?? '');
                            return (n == null || n < 30 || n > 250) ? 'Invalid' : null;
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: goal,
                    decoration: const InputDecoration(labelText: 'Primary Goal', border: OutlineInputBorder()),
                    items: ['Lose weight', 'Maintain', 'Gain muscle', 'Improve health']
                        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (v) => setSheetState(() => goal = v!),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: activity,
                          decoration: const InputDecoration(labelText: 'Activity', border: OutlineInputBorder()),
                          items: ['Sedentary', 'Light', 'Moderate', 'Active', 'Very active']
                              .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                              .toList(),
                          onChanged: (v) => setSheetState(() => activity = v!),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: diet,
                          decoration: const InputDecoration(labelText: 'Diet', border: OutlineInputBorder()),
                          items: ['Standard', 'Vegetarian', 'Vegan', 'Keto', 'Halal']
                              .map((e) => DropdownMenuItem(value: e, child: Text(e)))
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
                    decoration: const InputDecoration(labelText: 'Weekly Food Budget (EGP)', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(child: OutlinedButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel'))),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton(
                          onPressed: () {
                            if (!formKey.currentState!.validate()) return;
                            setState(() {
                              _fullName = nameCtrl.text.trim();
                              _gender = gender;
                              _age = int.parse(ageCtrl.text);
                              _heightCm = double.parse(heightCtrl.text);
                              _weightKg = double.parse(weightCtrl.text);
                              _goalWeightKg = double.parse(goalWeightCtrl.text);
                              _primaryGoal = goal;
                              _activityLevel = activity;
                              _dietaryPref = diet;
                              _weeklyBudget = double.tryParse(budgetCtrl.text) ?? _weeklyBudget;
                            });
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
    final ctrl = TextEditingController(text: _weightKg.toStringAsFixed(1));
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Weight Entry'),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Weight (kg)', border: OutlineInputBorder()),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              final val = double.tryParse(ctrl.text);
              if (val == null || val < 30 || val > 250) {
                _showToast('Enter a valid weight between 30-250 kg', isError: true);
                return;
              }
              setState(() {
                _weightKg = val;
                _weightHistory.add(WeightEntry('Today', val));
              });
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
    final waist = TextEditingController(text: '75');
    final chest = TextEditingController(text: '92');
    final hips = TextEditingController(text: '98');
    final fat = TextEditingController(text: '26.0');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Log Body Measurements'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: waist, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Waist (cm)')),
            TextField(controller: chest, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Chest (cm)')),
            TextField(controller: hips, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Hips (cm)')),
            TextField(controller: fat, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Body Fat (%)')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              setState(() {
                _measurements.insert(
                  0,
                  BodyMeasurement(
                    'Today',
                    double.tryParse(waist.text) ?? 75,
                    double.tryParse(chest.text) ?? 92,
                    double.tryParse(hips.text) ?? 98,
                    double.tryParse(fat.text) ?? 26,
                  ),
                );
              });
              Navigator.pop(ctx);
              _showToast('Measurements saved');
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _openAddConditionSheet() {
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
    final notesCtrl = TextEditingController();
    String selected = presets.keys.first;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(20, 0, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
        child: StatefulBuilder(
          builder: (ctx, setS) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Add Health Condition', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: presets.keys.map((k) => ChoiceChip(
                  selected: selected == k,
                  label: Text(k),
                  onSelected: (_) => setS(() => selected = k),
                )).toList(),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: notesCtrl,
                decoration: const InputDecoration(labelText: 'Optional Notes', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 14),
              FilledButton(
                onPressed: () {
                  setState(() {
                    _conditions.add(HealthCondition(
                      name: selected,
                      since: '2026',
                      notes: notesCtrl.text.trim(),
                      nutritionTip: presets[selected]!,
                    ));
                    _dayMeals = _buildMealsForMode(_globalPlanMode);
                  });
                  Navigator.pop(ctx);
                  _showToast('$selected added');
                },
                child: const Text('Add Condition'),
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
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Medication'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Medication Name')),
            TextField(controller: doseCtrl, decoration: const InputDecoration(labelText: 'Dose (e.g. 500mg)')),
            TextField(controller: timeCtrl, decoration: const InputDecoration(labelText: 'Time')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              if (nameCtrl.text.trim().isEmpty) return;
              setState(() {
                _medications.add(Medication(
                  id: DateTime.now().toString(),
                  name: nameCtrl.text.trim(),
                  dose: doseCtrl.text.trim().isEmpty ? '1 tab' : doseCtrl.text.trim(),
                  time: timeCtrl.text.trim(),
                ));
              });
              Navigator.pop(ctx);
              _showToast('Medication added & linked to Habits');
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _openAddIndicatorModal(HealthIndicator ind) {
    final ctrl = TextEditingController(text: ind.latestValue);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Add ${ind.name} Reading'),
        content: TextField(
          controller: ctrl,
          decoration: InputDecoration(labelText: 'Value (${ind.unit})', border: const OutlineInputBorder()),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              if (ctrl.text.trim().isEmpty) return;
              final parsed = double.tryParse(ctrl.text.split('/').first) ?? ind.history.last;
              setState(() {
                ind.latestValue = ctrl.text.trim();
                ind.history.add(parsed);
                if (ind.history.length > 7) ind.history.removeAt(0);
              });
              Navigator.pop(ctx);
              _showToast('${ind.name} updated');
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _openAddFoodSheet(String mealType) {
    final nameCtrl = TextEditingController();
    final kcalCtrl = TextEditingController();
    final pCtrl = TextEditingController(text: '20');
    final cCtrl = TextEditingController(text: '30');
    final fCtrl = TextEditingController(text: '10');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(20, 0, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Add Food to $mealType', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      setState(() {
                        _foodLogs.add(FoodLogItem(name: 'Scanned: Protein Bar', mealType: mealType, kcal: 220, protein: 20, carbs: 22, fats: 7));
                      });
                      Navigator.pop(ctx);
                      _showToast('Barcode scanned: Protein Bar (+220 kcal)');
                    },
                    icon: const Icon(Icons.qr_code_scanner, size: 18),
                    label: const Text('Scan Barcode'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      setState(() {
                        _foodLogs.add(FoodLogItem(name: 'AI Photo: Chicken Wrap', mealType: mealType, kcal: 390, protein: 32, carbs: 38, fats: 12));
                      });
                      Navigator.pop(ctx);
                      _showToast('Photo recognized: Chicken Wrap (+390 kcal)');
                    },
                    icon: const Icon(Icons.camera_alt_outlined, size: 18),
                    label: const Text('Photo AI'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Food Name', border: OutlineInputBorder())),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: TextField(controller: kcalCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Kcal', border: OutlineInputBorder()))),
                const SizedBox(width: 8),
                Expanded(child: TextField(controller: pCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Prot (g)', border: OutlineInputBorder()))),
                const SizedBox(width: 8),
                Expanded(child: TextField(controller: cCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Carbs (g)', border: OutlineInputBorder()))),
                const SizedBox(width: 8),
                Expanded(child: TextField(controller: fCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Fat (g)', border: OutlineInputBorder()))),
              ],
            ),
            const SizedBox(height: 14),
            FilledButton(
              onPressed: () {
                final kcal = int.tryParse(kcalCtrl.text);
                if (nameCtrl.text.trim().isEmpty || kcal == null || kcal <= 0) {
                  _showToast('Enter food name & valid calories', isError: true);
                  return;
                }
                setState(() {
                  _foodLogs.add(FoodLogItem(
                    name: nameCtrl.text.trim(),
                    mealType: mealType,
                    kcal: kcal,
                    protein: int.tryParse(pCtrl.text) ?? 0,
                    carbs: int.tryParse(cCtrl.text) ?? 0,
                    fats: int.tryParse(fCtrl.text) ?? 0,
                  ));
                });
                Navigator.pop(ctx);
                _showToast('Added ${nameCtrl.text.trim()} (+$kcal kcal)');
              },
              child: const Text('Log Food'),
            ),
          ],
        ),
      ),
    );
  }

  void _openLogSleepModal() {
    final ctrl = TextEditingController(text: _lastSleepHours.toStringAsFixed(1));
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Log Last Night\'s Sleep'),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Total Hours (e.g. 7.5)', border: OutlineInputBorder()),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              final h = double.tryParse(ctrl.text);
              if (h == null || h <= 0 || h > 20) return;
              setState(() => _lastSleepHours = h);
              Navigator.pop(ctx);
              _showToast('Logged ${h.toStringAsFixed(1)} hrs of sleep');
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _openAddHabitModal() {
    final nameCtrl = TextEditingController();
    final targetCtrl = TextEditingController(text: '15 mins');
    final timeCtrl = TextEditingController(text: '06:00 PM');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Custom Habit'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Habit Name')),
            TextField(controller: targetCtrl, decoration: const InputDecoration(labelText: 'Daily Target')),
            TextField(controller: timeCtrl, decoration: const InputDecoration(labelText: 'Reminder Time')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              if (nameCtrl.text.trim().isEmpty) return;
              setState(() {
                _customHabits.add(CustomHabit(
                  name: nameCtrl.text.trim(),
                  icon: Icons.star_outline,
                  target: targetCtrl.text.trim(),
                  time: timeCtrl.text.trim(),
                ));
              });
              Navigator.pop(ctx);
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
    Navigator.push(context, MaterialPageRoute(builder: (_) => CartPage(weeklyBudget: _weeklyBudget)));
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
            Text(w.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            Text('${w.durationMin} min • ${w.level} • ~${w.calories} kcal', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
            const SizedBox(height: 14),
            ...w.exercises.map((e) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Icon(Icons.check_circle_outline, size: 17, color: Theme.of(context).colorScheme.primary),
                  const SizedBox(width: 8),
                  Text(e, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w500)),
                ],
              ),
            )),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: w.completed
                  ? null
                  : () {
                      setState(() {
                        w.completed = true;
                        _burnedCalories += w.calories;
                        _activeMinutes += w.durationMin;
                      });
                      Navigator.pop(ctx);
                      _showToast('Workout completed! +${w.calories} kcal burned.');
                    },
              icon: const Icon(Icons.check),
              label: Text(w.completed ? 'Already Completed' : 'Mark as Completed (+${w.calories} kcal)'),
            ),
          ],
        ),
      ),
    );
  }

  void _openDoctorReportSheet() {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Doctor Health Summary', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                'Patient: $_fullName ($_age yrs, $_gender)\n'
                'Weight: ${_weightKg.toStringAsFixed(1)} kg | BMI: ${_bmi.toStringAsFixed(1)} ($_bmiCategory)\n'
                'Conditions: ${_conditions.isEmpty ? "None" : _conditions.map((e) => e.name).join(", ")}\n'
                'Medications: ${_medications.map((m) => "${m.name} ${m.dose}").join(", ")}\n'
                'Avg Steps: $_todaySteps/day | Target: $_dailyCalorieTarget kcal/day',
                style: const TextStyle(fontSize: 13, height: 1.5),
              ),
            ),
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: () {
                Navigator.pop(ctx);
                _showToast('Health summary exported & ready to share!');
              },
              icon: const Icon(Icons.download),
              label: const Text('Download / Share PDF'),
            ),
          ],
        ),
      ),
    );
  }
}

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
  bool shouldRepaint(covariant _RingPainter old) => old.progress != progress || old.color != color;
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
          text: TextSpan(text: labels[i], style: TextStyle(fontSize: 10, color: textColor)),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset((points[i].dx - tp.width / 2).clamp(0, size.width - tp.width), size.height - 14));
      }
    }
  }

  @override
  bool shouldRepaint(covariant _LineChartPainter old) => old.values.length != values.length;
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
  bool shouldRepaint(covariant _SparklinePainter old) => old.values.length != values.length;
}