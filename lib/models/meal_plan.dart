// lib/models/meal_plan.dart

class MealPlan {
  String id;
  DateTime startDate;
  int durationDays;
  String goal; // "lose_weight", "gain_weight", "maintain"
  List<DayPlan> days;
  int? targetCalories;

  MealPlan({
    required this.id,
    required this.startDate,
    required this.durationDays,
    required this.goal,
    required this.days,
    this.targetCalories,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'startDate': startDate.toIso8601String(),
    'durationDays': durationDays,
    'goal': goal,
    'days': days.map((d) => d.toJson()).toList(),
    'targetCalories': targetCalories,
  };

  factory MealPlan.fromJson(Map<String, dynamic> json) => MealPlan(
    id: json['id'] ?? '',
    startDate: DateTime.parse(json['startDate']),
    durationDays: json['durationDays'] ?? 7,
    goal: json['goal'] ?? 'maintain',
    days: (json['days'] as List?)
        ?.map((d) => DayPlan.fromJson(d))
        .toList() ??
        [],
    targetCalories: json['targetCalories'],
  );
}

class DayPlan {
  int dayNumber;
  String dayName;
  List<MealItem> breakfast;
  List<MealItem> lunch;
  List<MealItem> dinner;
  List<MealItem> snacks;
  int totalCalories;

  DayPlan({
    required this.dayNumber,
    required this.dayName,
    required this.breakfast,
    required this.lunch,
    required this.dinner,
    required this.snacks,
    required this.totalCalories,
  });

  Map<String, dynamic> toJson() => {
    'dayNumber': dayNumber,
    'dayName': dayName,
    'breakfast': breakfast.map((m) => m.toJson()).toList(),
    'lunch': lunch.map((m) => m.toJson()).toList(),
    'dinner': dinner.map((m) => m.toJson()).toList(),
    'snacks': snacks.map((m) => m.toJson()).toList(),
    'totalCalories': totalCalories,
  };

  factory DayPlan.fromJson(Map<String, dynamic> json) => DayPlan(
    dayNumber: json['dayNumber'] ?? 1,
    dayName: json['dayName'] ?? '',
    breakfast: (json['breakfast'] as List?)
        ?.map((m) => MealItem.fromJson(m))
        .toList() ??
        [],
    lunch: (json['lunch'] as List?)
        ?.map((m) => MealItem.fromJson(m))
        .toList() ??
        [],
    dinner: (json['dinner'] as List?)
        ?.map((m) => MealItem.fromJson(m))
        .toList() ??
        [],
    snacks: (json['snacks'] as List?)
        ?.map((m) => MealItem.fromJson(m))
        .toList() ??
        [],
    totalCalories: json['totalCalories'] ?? 0,
  );
}

class MealItem {
  String name;
  int calories;
  double? proteins;
  double? carbs;
  double? fats;
  String? portion;
  String? note;

  MealItem({
    required this.name,
    required this.calories,
    this.proteins,
    this.carbs,
    this.fats,
    this.portion,
    this.note,
  });

  Map<String, dynamic> toJson() => {
    'name': name,
    'calories': calories,
    'proteins': proteins,
    'carbs': carbs,
    'fats': fats,
    'portion': portion,
    'note': note,
  };

  factory MealItem.fromJson(Map<String, dynamic> json) => MealItem(
    name: json['name'] ?? '',
    calories: json['calories'] ?? 0,
    proteins: json['proteins']?.toDouble(),
    carbs: json['carbs']?.toDouble(),
    fats: json['fats']?.toDouble(),
    portion: json['portion'],
    note: json['note'],
  );
}