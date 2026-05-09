// lib/services/firebase_service.dart
// ✅ Utilise Firebase Realtime Database (RTDB)

import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/foundation.dart';

class FirebaseService {
  DatabaseReference? _db;
  bool _initialized = false;

  DatabaseReference get db {
    if (!_initialized) {
      try {
        _db = FirebaseDatabase.instance.ref();
        _initialized = true;
        debugPrint('✅ Firebase Database connectée');
      } catch (e) {
        debugPrint('❌ Firebase DB non initialisé: $e');
        // Ne pas throw, juste logger l'erreur
        _initialized = false;
      }
    }
    if (_db == null) {
      throw Exception('Base de données Firebase non initialisée');
    }
    return _db!;
  }

  // Vérifier si Firebase est disponible
  bool get isAvailable {
    try {
      FirebaseDatabase.instance.ref();
      return true;
    } catch (e) {
      return false;
    }
  }

  // ── Sauvegarder un scan ───────────────────────────────────────────────────
  // Dans firebase_service.dart, modifiez la méthode saveScan :

  Future<void> saveScan(String food, int calories,
      {Map<String, dynamic>? nutrition, String? mealType}) async {
    if (!isAvailable) {
      debugPrint('⚠️ Firebase non disponible, scan non sauvegardé');
      return;
    }

    try {
      await db.child('scans').push().set({
        "food": food,
        "calories": calories,
        "nutrition": nutrition ?? {},
        "mealType": mealType ?? 'Autre', // ✅ Ajouté
        "date": DateTime.now().toIso8601String(),
        "timestamp": DateTime.now().millisecondsSinceEpoch,
      });
      debugPrint('✅ Scan sauvegardé: $food - $calories kcal ($mealType)');
    } catch (e) {
      debugPrint('❌ Erreur sauvegarde scan: $e');
    }
  }

  // ── Récupérer tous les scans ──────────────────────────────────────────────
  Future<List<Map<String, dynamic>>> _getAllScans() async {
    if (!isAvailable) return [];

    try {
      final snap = await db.child('scans').get();
      if (!snap.exists || snap.value == null) return [];

      final raw = snap.value;
      if (raw is Map) {
        return raw.entries.map((e) {
          final val = Map<String, dynamic>.from(e.value as Map);
          val['_key'] = e.key.toString();
          return val;
        }).toList();
      }
      return [];
    } catch (e) {
      debugPrint('❌ Erreur récupération scans: $e');
      return [];
    }
  }

  // ── Calories d'aujourd'hui ────────────────────────────────────────────────
  Future<int> getTodayTotalCalories() async {
    try {
      final all = await _getAllScans();
      final today = DateTime.now();

      return all.where((doc) {
        final dateStr = doc['date'] as String?;
        if (dateStr == null) return false;
        final date = DateTime.tryParse(dateStr);
        return date != null &&
            date.year == today.year &&
            date.month == today.month &&
            date.day == today.day;
      }).fold<int>(0, (sum, d) => sum + ((d['calories'] as num?)?.toInt() ?? 0));
    } catch (e) {
      debugPrint('❌ getTodayTotalCalories: $e');
      return 0;
    }
  }

  // ── Moyenne calories 7 derniers jours ─────────────────────────────────────
  Future<int> getWeeklyAverageCalories() async {
    try {
      final all = await _getAllScans();
      final cutoff = DateTime.now().subtract(const Duration(days: 7));

      final recent = all.where((doc) {
        final dateStr = doc['date'] as String?;
        if (dateStr == null) return false;
        final date = DateTime.tryParse(dateStr);
        return date != null && date.isAfter(cutoff);
      }).toList();

      if (recent.isEmpty) return 0;
      final total = recent.fold<int>(
          0, (s, d) => s + ((d['calories'] as num?)?.toInt() ?? 0));
      return (total / 7).round();
    } catch (e) {
      debugPrint('❌ getWeeklyAverageCalories: $e');
      return 0;
    }
  }

  // ── Données journalières des 7 derniers jours ─────────────────────────────
  Future<Map<String, int>> getWeeklyDailyCalories() async {
    try {
      final today = DateTime.now();
      final Map<String, int> result = {};

      // Initialiser les 7 jours
      for (int i = 6; i >= 0; i--) {
        final day = today.subtract(Duration(days: i));
        final key =
            '${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';
        result[key] = 0;
      }

      final all = await _getAllScans();
      final cutoff = today.subtract(const Duration(days: 6));

      for (var doc in all) {
        final dateStr = doc['date'] as String?;
        if (dateStr == null) continue;
        final date = DateTime.tryParse(dateStr);
        if (date == null || date.isBefore(cutoff)) continue;

        final key =
            '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
        if (result.containsKey(key)) {
          result[key] =
              (result[key] ?? 0) + ((doc['calories'] as num?)?.toInt() ?? 0);
        }
      }

      return result;
    } catch (e) {
      debugPrint('❌ getWeeklyDailyCalories: $e');
      return {};
    }
  }

  // ── Nombre de scans aujourd'hui ───────────────────────────────────────────
  Future<int> getTodayScanCount() async {
    try {
      final all = await _getAllScans();
      final today = DateTime.now();

      return all.where((doc) {
        final dateStr = doc['date'] as String?;
        if (dateStr == null) return false;
        final date = DateTime.tryParse(dateStr);
        return date != null &&
            date.year == today.year &&
            date.month == today.month &&
            date.day == today.day;
      }).length;
    } catch (e) {
      return 0;
    }
  }

  // ── Total scans ───────────────────────────────────────────────────────────
  Future<int> getTotalScanCount() async {
    try {
      final all = await _getAllScans();
      return all.length;
    } catch (e) {
      return 0;
    }
  }

  // ── Macronutriments du jour ───────────────────────────────────────────────
  Future<Map<String, double>> getTodayMacros() async {
    try {
      final all = await _getAllScans();
      final today = DateTime.now();

      final todayScans = all.where((doc) {
        final dateStr = doc['date'] as String?;
        if (dateStr == null) return false;
        final date = DateTime.tryParse(dateStr);
        return date != null &&
            date.year == today.year &&
            date.month == today.month &&
            date.day == today.day;
      });

      double proteins = 0, carbs = 0, fats = 0;
      for (var doc in todayScans) {
        final nutrition = doc['nutrition'];
        if (nutrition is Map) {
          proteins += (nutrition['proteins'] as num?)?.toDouble() ?? 0;
          carbs += (nutrition['carbs'] as num?)?.toDouble() ?? 0;
          fats += (nutrition['fats'] as num?)?.toDouble() ?? 0;
        }
      }

      return {'proteins': proteins, 'carbs': carbs, 'fats': fats};
    } catch (e) {
      return {'proteins': 0, 'carbs': 0, 'fats': 0};
    }
  }

  // ── Repas récents ─────────────────────────────────────────────────────────
  Future<List<Map<String, dynamic>>> getRecentMeals({int limit = 5}) async {
    try {
      final all = await _getAllScans();

      all.sort((a, b) {
        final aTs = (a['timestamp'] as num?)?.toInt() ?? 0;
        final bTs = (b['timestamp'] as num?)?.toInt() ?? 0;
        return bTs.compareTo(aTs);
      });

      return all.take(limit).map((d) {
        DateTime date = DateTime.now();
        final dateStr = d['date'] as String?;
        if (dateStr != null) date = DateTime.tryParse(dateStr) ?? date;

        return {
          'food': d['food'] ?? 'Inconnu',
          'calories': (d['calories'] as num?)?.toInt() ?? 0,
          'date': date,
          'nutrition': d['nutrition'] ?? {},
        };
      }).toList();
    } catch (e) {
      return [];
    }
  }

  // ── Streak (jours consécutifs) ────────────────────────────────────────────
  Future<int> getCurrentStreak() async {
    try {
      final all = await _getAllScans();
      if (all.isEmpty) return 0;

      final Set<String> daysWithScans = {};
      for (var doc in all) {
        final dateStr = doc['date'] as String?;
        if (dateStr == null) continue;
        final date = DateTime.tryParse(dateStr);
        if (date == null) continue;
        final key =
            '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
        daysWithScans.add(key);
      }

      final today = DateTime.now();
      int streak = 0;

      for (int i = 0; i < 30; i++) {
        final day = today.subtract(Duration(days: i));
        final key =
            '${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';

        if (daysWithScans.contains(key)) {
          streak++;
        } else if (i > 0) {
          break;
        }
      }

      return streak;
    } catch (e) {
      return 0;
    }
  }
}