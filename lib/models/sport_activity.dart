// lib/models/sport_activity.dart

class SportActivity {
  String id;
  String type;
  int durationMinutes;
  int? caloriesBurned;
  DateTime date;
  String? notes;

  SportActivity({
    required this.id,
    required this.type,
    required this.durationMinutes,
    this.caloriesBurned,
    required this.date,
    this.notes,
  });

  static Map<String, double> metValues = {
    'walking': 3.5, 'running': 9.8, 'fitness': 5.0, 'musculation': 6.0,
    'cardio': 7.0, 'cycling': 8.0, 'swimming': 8.0, 'yoga': 3.0, 'other': 4.0,
  };

  // ✅ Labels multilingues
  static Map<String, Map<String, String>> typeLabels = {
    'walking': {'fr': '🚶 Marche', 'en': '🚶 Walking', 'ar': '🚶 مشي'},
    'running': {'fr': '🏃 Course', 'en': '🏃 Running', 'ar': '🏃 جري'},
    'fitness': {'fr': '💪 Fitness', 'en': '💪 Fitness', 'ar': '💪 لياقة'},
    'musculation': {'fr': '🏋️ Musculation', 'en': '🏋️ Bodybuilding', 'ar': '🏋️ كمال أجسام'},
    'cardio': {'fr': '❤️ Cardio', 'en': '❤️ Cardio', 'ar': '❤️ كارديو'},
    'cycling': {'fr': '🚴 Vélo', 'en': '🚴 Cycling', 'ar': '🚴 دراجة'},
    'swimming': {'fr': '🏊 Natation', 'en': '🏊 Swimming', 'ar': '🏊 سباحة'},
    'yoga': {'fr': '🧘 Yoga', 'en': '🧘 Yoga', 'ar': '🧘 يوغا'},
    'other': {'fr': '⚡ Autre', 'en': '⚡ Other', 'ar': '⚡ أخرى'},
  };

  static Map<String, String> typeIcons = {
    'walking': '🚶', 'running': '🏃', 'fitness': '💪', 'musculation': '🏋️',
    'cardio': '❤️', 'cycling': '🚴', 'swimming': '🏊', 'yoga': '🧘', 'other': '⚡',
  };

  static int calculateCaloriesBurned({required String activityType, required int durationMinutes, required double weightKg}) {
    double met = metValues[activityType] ?? 4.0;
    double hours = durationMinutes / 60.0;
    return (met * weightKg * hours).round();
  }

  String getTypeLabel(String lang) => typeLabels[type]?[lang] ?? typeLabels[type]?['fr'] ?? type;
  String get typeLabel => getTypeLabel('fr');
  String get typeIcon => typeIcons[type] ?? '⚡';

  Map<String, dynamic> toJson() => {
    'id': id, 'type': type, 'durationMinutes': durationMinutes,
    'caloriesBurned': caloriesBurned, 'date': date.toIso8601String(), 'notes': notes,
  };

  factory SportActivity.fromJson(Map<String, dynamic> json) => SportActivity(
    id: json['id'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
    type: json['type'] ?? 'other',
    durationMinutes: json['durationMinutes'] ?? 0,
    caloriesBurned: json['caloriesBurned'],
    date: json['date'] != null ? DateTime.parse(json['date']) : DateTime.now(),
    notes: json['notes'],
  );
}