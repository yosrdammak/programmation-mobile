// lib/models/user_profile.dart

class UserProfile {
  String? id;
  String name;
  String gender;
  int age;
  double height;
  double initialWeight;
  double targetWeight;
  DateTime createdAt;
  List<WeightRecord> weightHistory;

  UserProfile({
    this.id,
    required this.name,
    required this.gender,
    required this.age,
    required this.height,
    required this.initialWeight,
    required this.targetWeight,
    required this.createdAt,
    required this.weightHistory,
  });

  double getBMI() {
    double heightInMeters = height / 100;
    return initialWeight / (heightInMeters * heightInMeters);
  }

  String getBMICategory({String lang = 'fr'}) {
    double bmi = getBMI();
    if (bmi < 18.5) return lang == 'ar' ? 'نقص الوزن' : lang == 'en' ? 'Underweight' : 'Insuffisance pondérale';
    if (bmi < 25) return lang == 'ar' ? 'وزن طبيعي' : lang == 'en' ? 'Normal weight' : 'Poids normal';
    if (bmi < 30) return lang == 'ar' ? 'زيادة وزن' : lang == 'en' ? 'Overweight' : 'Surpoids';
    return lang == 'ar' ? 'سمنة' : lang == 'en' ? 'Obesity' : 'Obésité';
  }

  String getBMICategoryLocalized({String lang = 'fr'}) {
    double bmi = getBMI();
    if (gender == "male") {
      if (bmi < 20) return lang == 'ar' ? 'وزن غير كاف' : lang == 'en' ? 'Underweight' : 'Poids insuffisant';
      if (bmi < 25) return lang == 'ar' ? 'وزن مثالي 🎯' : lang == 'en' ? 'Ideal weight 🎯' : 'Poids idéal 🎯';
      if (bmi < 30) return lang == 'ar' ? 'زيادة وزن معتدلة' : lang == 'en' ? 'Moderate overweight' : 'Surpoids modéré';
      return lang == 'ar' ? 'زيادة وزن كبيرة' : lang == 'en' ? 'Significant overweight' : 'Surpoids important';
    } else {
      if (bmi < 19) return lang == 'ar' ? 'وزن غير كاف' : lang == 'en' ? 'Underweight' : 'Poids insuffisant';
      if (bmi < 24) return lang == 'ar' ? 'وزن مثالي 🎯' : lang == 'en' ? 'Ideal weight 🎯' : 'Poids idéal 🎯';
      if (bmi < 29) return lang == 'ar' ? 'زيادة وزن معتدلة' : lang == 'en' ? 'Moderate overweight' : 'Surpoids modéré';
      return lang == 'ar' ? 'زيادة وزن كبيرة' : lang == 'en' ? 'Significant overweight' : 'Surpoids important';
    }
  }

  int getDailyCalorieRecommendation() {
    double bmr;
    if (gender == "male") {
      bmr = 88.362 + (13.397 * initialWeight) + (4.799 * height) - (5.677 * age);
    } else {
      bmr = 447.593 + (9.247 * initialWeight) + (3.098 * height) - (4.330 * age);
    }
    double maintenance = bmr * 1.55;

    if (initialWeight > targetWeight) return (maintenance - 500).round();
    if (initialWeight == targetWeight) return maintenance.round();
    return (maintenance + 500).round();
  }

  double getWeightProgress() {
    double totalToLose = (initialWeight - targetWeight).abs();
    double lost = (initialWeight - (weightHistory.isNotEmpty ? weightHistory.last.weight : initialWeight)).abs();
    if (totalToLose == 0) return 1.0;
    return (lost / totalToLose).clamp(0.0, 1.0);
  }

  Map<String, dynamic> toJson() => {
    'id': id, 'name': name, 'gender': gender, 'age': age,
    'height': height, 'initialWeight': initialWeight, 'targetWeight': targetWeight,
    'createdAt': createdAt.toIso8601String(), 'weightHistory': weightHistory.map((w) => w.toJson()).toList(),
  };

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
    id: json['id'], name: json['name'] ?? '', gender: json['gender'] ?? 'male',
    age: json['age'] ?? 0, height: (json['height'] ?? 0).toDouble(),
    initialWeight: (json['initialWeight'] ?? 0).toDouble(), targetWeight: (json['targetWeight'] ?? 0).toDouble(),
    createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : DateTime.now(),
    weightHistory: json['weightHistory'] != null ? (json['weightHistory'] as List).map((w) => WeightRecord.fromJson(w)).toList() : [],
  );
}

class WeightRecord {
  DateTime date;
  double weight;
  String? note;

  WeightRecord({required this.date, required this.weight, this.note});

  Map<String, dynamic> toJson() => {'date': date.toIso8601String(), 'weight': weight, 'note': note};

  factory WeightRecord.fromJson(Map<String, dynamic> json) => WeightRecord(
    date: json['date'] != null ? DateTime.parse(json['date']) : DateTime.now(),
    weight: (json['weight'] ?? 0).toDouble(), note: json['note'],
  );
}