import 'package:flutter/material.dart';

class WeightEntry {
  final String date;
  final double kg;
  WeightEntry(this.date, this.kg);
}

class BodyMeasurement {
  final String date;
  final double waist;
  final double chest;
  final double hips;
  final double bodyFat;
  BodyMeasurement(this.date, this.waist, this.chest, this.hips, this.bodyFat);
}

class HealthCondition {
  final String name;
  final String since;
  final String notes;
  final String nutritionTip;
  HealthCondition({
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
  final String name;
  final String unit;
  final IconData icon;
  final Color color;
  String latestValue;
  final List<double> history;
  HealthIndicator({
    required this.name,
    required this.unit,
    required this.icon,
    required this.color,
    required this.latestValue,
    required this.history,
  });
}

class FoodLogItem {
  final String name;
  final String mealType;
  final int kcal;
  final int protein;
  final int carbs;
  final int fats;
  FoodLogItem({
    required this.name,
    required this.mealType,
    required this.kcal,
    required this.protein,
    required this.carbs,
    required this.fats,
  });
}

class CustomHabit {
  final String name;
  final IconData icon;
  final String target;
  String time;
  bool reminderOn;
  bool completedToday;
  CustomHabit({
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
    this.eaten = false,
    this.skipped = false,
  });
}

class WorkoutItem {
  final String name;
  final int durationMin;
  final String level;
  final int calories;
  final bool equipmentFree;
  final List<String> exercises;
  bool completed;
  WorkoutItem({
    required this.name,
    required this.durationMin,
    required this.level,
    required this.calories,
    required this.equipmentFree,
    required this.exercises,
    this.completed = false,
  });
}

