import 'package:flutter/material.dart';

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

const _monthsLong = [
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December',
];

const weekdayShort = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

/// "Nov 06"
String shortDate(DateTime d) =>
    '${_months[d.month - 1]} ${d.day.toString().padLeft(2, '0')}';

/// "March 2024"
String monthYear(DateTime d) => '${_monthsLong[d.month - 1]} ${d.year}';

/// "2026-12-17" - the key of one day in the database.
String dayKey(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

class WeightEntry {
  final String id;
  final DateTime at;
  final double kg;
  WeightEntry({required this.id, required this.at, required this.kg});
  String get date => shortDate(at);
}

class BodyMeasurement {
  final String id;
  final DateTime at;
  final double waist;
  final double chest;
  final double hips;
  final double bodyFat;
  BodyMeasurement({
    required this.id,
    required this.at,
    required this.waist,
    required this.chest,
    required this.hips,
    required this.bodyFat,
  });
  String get date => shortDate(at);
}

class HealthCondition {
  final String id;
  final String name;
  final String since;
  final String notes;
  final String nutritionTip;
  HealthCondition({
    required this.id,
    required this.name,
    required this.since,
    this.notes = '',
    required this.nutritionTip,
  });
}

class Medication {
  final String id;
  final String name;
  final String dose;
  String time;
  bool reminderOn;
  bool takenToday;
  Medication({
    required this.id,
    required this.name,
    required this.dose,
    required this.time,
    this.reminderOn = true,
    this.takenToday = false,
  });
}

class HealthIndicator {
  final String id;
  final String name;
  final String unit;
  final IconData icon;
  final Color color;
  String latestValue;
  final List<double> history;
  HealthIndicator({
    required this.id,
    required this.name,
    required this.unit,
    required this.icon,
    required this.color,
    this.latestValue = '',
    List<double>? history,
  }) : history = history ?? [];
}

class FoodLogItem {
  final String id;
  final String dateKey;
  final String name;
  final String mealType;
  final int kcal;
  final int protein;
  final int carbs;
  final int fats;
  FoodLogItem({
    required this.id,
    required this.dateKey,
    required this.name,
    required this.mealType,
    required this.kcal,
    required this.protein,
    required this.carbs,
    required this.fats,
  });
}

class CustomHabit {
  final String id;
  final String name;
  final IconData icon;
  final String target;
  String time;
  bool reminderOn;
  bool completedToday;
  CustomHabit({
    required this.id,
    required this.name,
    required this.icon,
    required this.target,
    required this.time,
    this.reminderOn = true,
    this.completedToday = false,
  });
}

enum PlanMode { restaurant, supermarket, cookOwn, general }

class PlannedMeal {
  final String slot;
  PlanMode mode;
  String title;
  String subtitle;
  int kcal;
  int protein;
  int carbs;
  int fats;
  double price;
  String? productId;
  String? imageUrl;
  bool eaten;
  bool skipped;
  PlannedMeal({
    required this.slot,
    required this.mode,
    required this.title,
    required this.subtitle,
    required this.kcal,
    required this.protein,
    required this.carbs,
    required this.fats,
    required this.price,
    this.productId,
    this.imageUrl,
    this.eaten = false,
    this.skipped = false,
  });
}

class WorkoutItem {
  final String id;
  final String name;
  final int durationMin;
  final String level;
  final int calories;
  final bool equipmentFree;
  final List<String> exercises;
  bool completed;
  WorkoutItem({
    required this.id,
    required this.name,
    required this.durationMin,
    required this.level,
    required this.calories,
    required this.equipmentFree,
    required this.exercises,
    this.completed = false,
  });
}
