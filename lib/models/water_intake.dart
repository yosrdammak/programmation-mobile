// lib/models/water_intake.dart

class WaterIntake {
  String id;
  int amountMl;
  DateTime timestamp;

  WaterIntake({
    required this.id,
    required this.amountMl,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'amountMl': amountMl,
    'timestamp': timestamp.toIso8601String(),
  };

  factory WaterIntake.fromJson(Map<String, dynamic> json) => WaterIntake(
    id: json['id'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
    amountMl: json['amountMl'] ?? 0,
    timestamp: json['timestamp'] != null
        ? DateTime.parse(json['timestamp'])
        : DateTime.now(),
  );
}

class WaterTracker {
  static const int dailyGoalMl = 2000;
  static const int reminderIntervalMinutes = 90;

  static int getTodayIntake(List<WaterIntake> records) {
    final today = DateTime.now();
    return records
        .where((r) => r.timestamp.year == today.year && r.timestamp.month == today.month && r.timestamp.day == today.day)
        .fold(0, (sum, r) => sum + r.amountMl);
  }

  static double getProgress(List<WaterIntake> records) {
    int intake = getTodayIntake(records);
    return (intake / dailyGoalMl).clamp(0.0, 1.0);
  }

  static int getGlassesCount(List<WaterIntake> records) {
    return (getTodayIntake(records) / 250).floor();
  }

  /// Returns motivational message based on intake
  static String getMotivationalMessage(int intakeMl, {String lang = 'fr'}) {
    double percent = intakeMl / dailyGoalMl;
    if (percent == 0) return lang == 'ar' ? '💧 ابدأ يومك بكوب من الماء!' : lang == 'en' ? "💧 Start your day with a glass of water!" : "💧 Commencez votre journée avec un verre d'eau !";
    if (percent < 0.25) return lang == 'ar' ? '💧 بداية جيدة! استمر في الشرب.' : lang == 'en' ? "💧 Good start! Keep hydrating." : "💧 Bon début ! Continuez à vous hydrater.";
    if (percent < 0.5) return lang == 'ar' ? '💧 جيد! أنت في منتصف الهدف.' : lang == 'en' ? "💧 Good! You're halfway there." : "💧 Bien ! Vous êtes à la moitié de l'objectif.";
    if (percent < 0.75) return lang == 'ar' ? '💧 ممتاز! فقط بضعة أكواب أخرى.' : lang == 'en' ? "💧 Excellent! Just a few more glasses." : "💧 Excellent ! Plus que quelques verres.";
    if (percent < 1.0) return lang == 'ar' ? '💧 كدت تصل! مجهود أخير.' : lang == 'en' ? "💧 Almost there! One last effort." : "💧 Presque là ! Encore un petit effort.";
    return lang == 'ar' ? '🎉 تم تحقيق الهدف! أحسنت على شرب الماء.' : lang == 'en' ? "🎉 Goal reached! Great job staying hydrated." : "🎉 Objectif atteint ! Bravo pour votre hydratation.";
  }

  static const List<int> quickAddOptions = [150, 250, 330, 500];

  static List<String> getQuickAddLabels(String lang) {
    switch (lang) {
      case 'ar': return ["رشفة صغيرة\n150مل", "كوب\n250مل", "علبة\n330مل", "زجاجة\n500مل"];
      case 'en': return ["Small sip\n150ml", "Glass\n250ml", "Can\n330ml", "Bottle\n500ml"];
      default: return ["Petite gorgée\n150ml", "Verre\n250ml", "Canette\n330ml", "Bouteille\n500ml"];
    }
  }

  static const List<String> quickAddLabels = [
    "Petite gorgée\n150ml", "Verre\n250ml", "Canette\n330ml", "Bouteille\n500ml",
  ];
}