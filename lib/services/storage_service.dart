// lib/services/storage_service.dart

import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_profile.dart';
import '../models/health_profile.dart';
import '../models/sport_activity.dart';
import '../models/water_intake.dart';
import '../models/meal_plan.dart';

class StorageService {
  static const String _profileKey = 'user_profile';
  static const String _healthProfileKey = 'health_profile';
  static const String _scansKey = 'scans';
  static const String _waterKey = 'water_intake';
  static const String _sportKey = 'sport_activities';
  static const String _mealPlanKey = 'meal_plan';
  static const String _settingsKey = 'app_settings';
  static const String _checkedMealsKey = 'checked_meals';

  // ─── User Profile ──────────────────────────────────────────────────────────
  Future<void> saveProfile(UserProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_profileKey, jsonEncode(profile.toJson()));
  }

  Future<UserProfile?> getProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_profileKey);
    if (jsonString != null) {
      try {
        return UserProfile.fromJson(jsonDecode(jsonString));
      } catch (e) {
        print('❌ Erreur lecture profil: $e');
      }
    }
    return null;
  }

  // ─── Health Profile ────────────────────────────────────────────────────────
  Future<void> saveHealthProfile(HealthProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_healthProfileKey, jsonEncode(profile.toJson()));
  }

  Future<HealthProfile?> getHealthProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_healthProfileKey);
    if (jsonString != null) {
      try {
        return HealthProfile.fromJson(jsonDecode(jsonString));
      } catch (e) {
        print('❌ Erreur lecture santé: $e');
      }
    }
    return null;
  }

  // ─── Scans ─────────────────────────────────────────────────────────────────
  Future<void> addScan(Map<String, dynamic> scan) async {
    final prefs = await SharedPreferences.getInstance();
    final scans = await getScans();
    scans.add(scan);
    final scansJson = scans.map((s) => jsonEncode(s)).toList();
    await prefs.setStringList(_scansKey, scansJson);
  }

  Future<List<Map<String, dynamic>>> getScans() async {
    final prefs = await SharedPreferences.getInstance();
    final scansJson = prefs.getStringList(_scansKey) ?? [];
    return scansJson.map((json) {
      try {
        return Map<String, dynamic>.from(jsonDecode(json));
      } catch (e) {
        return <String, dynamic>{};
      }
    }).where((m) => m.isNotEmpty).toList();
  }

  /// Remplacer tous les scans (pour la suppression)
  Future<void> replaceAllScans(List<Map<String, dynamic>> scans) async {
    final prefs = await SharedPreferences.getInstance();
    final scansJson = scans.map((s) => jsonEncode(s)).toList();
    await prefs.setStringList(_scansKey, scansJson);
  }

  // ─── Water Intake ──────────────────────────────────────────────────────────
  Future<void> addWaterIntake(WaterIntake intake) async {
    final prefs = await SharedPreferences.getInstance();
    final list = await getWaterIntakes();
    list.add(intake);
    final cutoff = DateTime.now().subtract(const Duration(days: 30));
    final filtered = list.where((w) => w.timestamp.isAfter(cutoff)).toList();
    await prefs.setStringList(
      _waterKey,
      filtered.map((w) => jsonEncode(w.toJson())).toList(),
    );
  }

  Future<List<WaterIntake>> getWaterIntakes() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = prefs.getStringList(_waterKey) ?? [];
    return jsonList.map((j) {
      try {
        return WaterIntake.fromJson(jsonDecode(j));
      } catch (e) {
        return WaterIntake(id: '', amountMl: 0, timestamp: DateTime.now());
      }
    }).where((w) => w.id.isNotEmpty).toList();
  }

  Future<List<WaterIntake>> getTodayWaterIntakes() async {
    final all = await getWaterIntakes();
    final today = DateTime.now();
    return all
        .where((w) =>
    w.timestamp.year == today.year &&
        w.timestamp.month == today.month &&
        w.timestamp.day == today.day)
        .toList();
  }

  /// Remplacer toutes les entrées d'eau (pour la suppression)
  Future<void> replaceAllWaterIntakes(List<WaterIntake> intakes) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _waterKey,
      intakes.map((w) => jsonEncode(w.toJson())).toList(),
    );
  }

  // ─── Sport Activities ──────────────────────────────────────────────────────
  Future<void> addSportActivity(SportActivity activity) async {
    final prefs = await SharedPreferences.getInstance();
    final list = await getSportActivities();
    list.add(activity);
    await prefs.setStringList(
      _sportKey,
      list.map((a) => jsonEncode(a.toJson())).toList(),
    );
  }

  Future<List<SportActivity>> getSportActivities() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = prefs.getStringList(_sportKey) ?? [];
    return jsonList.map((j) {
      try {
        return SportActivity.fromJson(jsonDecode(j));
      } catch (e) {
        return SportActivity(
            id: '', type: 'other', durationMinutes: 0, date: DateTime.now());
      }
    }).where((a) => a.id.isNotEmpty).toList();
  }

  Future<List<SportActivity>> getTodaySportActivities() async {
    final all = await getSportActivities();
    final today = DateTime.now();
    return all
        .where((a) =>
    a.date.year == today.year &&
        a.date.month == today.month &&
        a.date.day == today.day)
        .toList();
  }

  Future<void> deleteSportActivity(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final list = await getSportActivities();
    list.removeWhere((a) => a.id == id);
    await prefs.setStringList(
      _sportKey,
      list.map((a) => jsonEncode(a.toJson())).toList(),
    );
  }

  // ─── Meal Plan ─────────────────────────────────────────────────────────────
  Future<void> saveMealPlan(MealPlan plan) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_mealPlanKey, jsonEncode(plan.toJson()));
  }

  Future<MealPlan?> getMealPlan() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_mealPlanKey);
    if (jsonString != null) {
      try {
        return MealPlan.fromJson(jsonDecode(jsonString));
      } catch (e) {
        print('❌ Erreur lecture plan: $e');
      }
    }
    return null;
  }

  // ─── Checked Meals ─────────────────────────────────────────────────────────
  Future<void> saveCheckedMeals(Set<String> checkedMeals) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_checkedMealsKey, checkedMeals.toList());
  }

  Future<Set<String>> getCheckedMeals() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_checkedMealsKey);
    if (list != null) {
      return list.toSet();
    }
    return {};
  }

  Future<void> clearCheckedMeals() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_checkedMealsKey);
  }

  // ─── App Settings ──────────────────────────────────────────────────────────
  Future<AppSettings> getSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_settingsKey);
    if (jsonString != null) {
      try {
        return AppSettings.fromJson(jsonDecode(jsonString));
      } catch (e) {
        print('❌ Erreur lecture paramètres: $e');
      }
    }
    return AppSettings();
  }

  Future<void> saveSettings(AppSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_settingsKey, jsonEncode(settings.toJson()));
  }
}

// ─── App Settings Model ────────────────────────────────────────────────────
class AppSettings {
  bool darkMode;
  bool waterReminders;
  bool dailySummaryNotification;
  bool weightReminder;
  bool soundEffects;
  bool vibration;
  String language;

  AppSettings({
    this.darkMode = false,
    this.waterReminders = true,
    this.dailySummaryNotification = true,
    this.weightReminder = true,
    this.soundEffects = true,
    this.vibration = true,
    this.language = 'fr',
  });

  AppSettings copyWith({
    bool? darkMode,
    bool? waterReminders,
    bool? dailySummaryNotification,
    bool? weightReminder,
    bool? soundEffects,
    bool? vibration,
    String? language,
  }) {
    return AppSettings(
      darkMode: darkMode ?? this.darkMode,
      waterReminders: waterReminders ?? this.waterReminders,
      dailySummaryNotification: dailySummaryNotification ?? this.dailySummaryNotification,
      weightReminder: weightReminder ?? this.weightReminder,
      soundEffects: soundEffects ?? this.soundEffects,
      vibration: vibration ?? this.vibration,
      language: language ?? this.language,
    );
  }

  Map<String, dynamic> toJson() => {
    'darkMode': darkMode,
    'waterReminders': waterReminders,
    'dailySummaryNotification': dailySummaryNotification,
    'weightReminder': weightReminder,
    'soundEffects': soundEffects,
    'vibration': vibration,
    'language': language,
  };

  factory AppSettings.fromJson(Map<String, dynamic> json) => AppSettings(
    darkMode: json['darkMode'] ?? false,
    waterReminders: json['waterReminders'] ?? true,
    dailySummaryNotification: json['dailySummaryNotification'] ?? true,
    weightReminder: json['weightReminder'] ?? true,
    soundEffects: json['soundEffects'] ?? true,
    vibration: json['vibration'] ?? true,
    language: json['language'] ?? 'fr',
  );
}