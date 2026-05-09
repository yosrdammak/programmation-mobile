// lib/core/utils.dart
import 'package:flutter/material.dart';
import '../services/storage_service.dart';

class Utils {
  static String getAdvice(int calories, {String language = 'fr'}) {
    if (calories > 500) {
      switch (language) {
        case 'en': return "⚠️ Too caloric - Consume in moderation";
        case 'ar': return "⚠️ عالي السعرات - تناوله باعتدال";
        default: return "⚠️ Trop calorique - À consommer avec modération";
      }
    }
    if (calories < 100) {
      switch (language) {
        case 'en': return "🥗 Very light - Perfect for a snack";
        case 'ar': return "🥗 خفيف جداً - مثالي للوجبات الخفيفة";
        default: return "🥗 Très léger - Parfait pour une collation";
      }
    }
    switch (language) {
      case 'en': return "✅ Good balance - Excellent choice!";
      case 'ar': return "✅ متوازن - خيار ممتاز!";
      default: return "✅ Bon équilibre - Excellente option !";
    }
  }

  static Color getCalorieColor(int calories) {
    if (calories > 500) return Colors.red;
    if (calories < 100) return Colors.orange;
    return Colors.green;
  }

  static String formatCalories(int calories) {
    return "$calories kcal";
  }

  // ✅ Nouvelle méthode : obtenir la langue actuelle
  static Future<String> getCurrentLanguage() async {
    try {
      final settings = await StorageService().getSettings();
      return settings.language;
    } catch (e) {
      return 'fr';
    }
  }
}