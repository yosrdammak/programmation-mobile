// lib/services/static_meal_plan_service.dart
// ✅ Plan nutritionnel adapté à la cuisine tunisienne
// ✅ Régénération aléatoire à chaque appel
// ✅ Noms des jours en 3 langues

import 'dart:math';
import '../models/meal_plan.dart';
import '../models/user_profile.dart';
import '../models/health_profile.dart';

class StaticMealPlanService {
  static final Random _random = Random();

  // ✅ Noms des jours en 3 langues
  static const Map<String, List<String>> _dayNames = {
    'fr': ['Lundi', 'Mardi', 'Mercredi', 'Jeudi', 'Vendredi', 'Samedi', 'Dimanche'],
    'en': ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'],
    'ar': ['الإثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد'],
  };

  static Future<MealPlan> generateMealPlan({
    required UserProfile profile,
    required HealthProfile? healthProfile,
    int? seed,
    String lang = 'fr',
  }) async {
    await Future.delayed(const Duration(milliseconds: 800));

    final String goal;
    if (profile.initialWeight > profile.targetWeight) {
      goal = 'perte de poids';
    } else if (profile.initialWeight < profile.targetWeight) {
      goal = 'prise de masse';
    } else {
      goal = 'maintien';
    }

    final calories = profile.getDailyCalorieRecommendation();
    final int randomSeed = seed ?? DateTime.now().millisecondsSinceEpoch;
    final days_lang = _dayNames[lang] ?? _dayNames['fr']!;

    List<DayPlan> days;
    switch (goal) {
      case 'perte de poids':
        days = _getWeightLossPlan(calories, randomSeed, days_lang);
        break;
      case 'prise de masse':
        days = _getMuscleGainPlan(calories, randomSeed, days_lang);
        break;
      default:
        days = _getMaintenancePlan(calories, randomSeed, days_lang);
    }

    if (healthProfile != null) {
      days = _applyHealthRestrictions(days, healthProfile);
    }

    return MealPlan(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      startDate: DateTime.now(),
      durationDays: 7,
      goal: goal,
      targetCalories: calories,
      days: days,
    );
  }

  // PLAN PERTE DE POIDS
  static List<DayPlan> _getWeightLossPlan(int targetCalories, int seed, List<String> dayNames) {
    final rng = Random(seed);
    final factor = targetCalories / 1600;

    final breakfastOptions = [
      [MealItem(name: 'Thé à la menthe sans sucre', calories: (5 * factor).round(), portion: '1 verre', proteins: 0, carbs: 1, fats: 0), MealItem(name: 'Pain complet + huile d\'olive + zaatar', calories: (180 * factor).round(), portion: '1 tranche', proteins: 5, carbs: 25, fats: 8), MealItem(name: 'Fromage kiri (x2)', calories: (100 * factor).round(), portion: '2 portions', proteins: 6, carbs: 2, fats: 8)],
      [MealItem(name: 'Lben (lait fermenté)', calories: (100 * factor).round(), portion: '250ml', proteins: 8, carbs: 10, fats: 3), MealItem(name: 'Bsissa (farine d\'orge grillé)', calories: (200 * factor).round(), portion: '50g', proteins: 7, carbs: 35, fats: 4), MealItem(name: 'Dattes fraîches (x3)', calories: (80 * factor).round(), portion: '3 dattes', proteins: 1, carbs: 20, fats: 0)],
      [MealItem(name: 'Œufs à la coque (x2)', calories: (155 * factor).round(), portion: '2 œufs', proteins: 13, carbs: 2, fats: 11), MealItem(name: 'Pain arabe complet', calories: (130 * factor).round(), portion: '1 galette', proteins: 5, carbs: 26, fats: 1), MealItem(name: 'Tomates fraîches', calories: (35 * factor).round(), portion: '2 moyennes', proteins: 2, carbs: 7, fats: 0)],
      [MealItem(name: 'Café au lait léger', calories: (80 * factor).round(), portion: '1 tasse', proteins: 4, carbs: 8, fats: 3), MealItem(name: 'Mlawi léger (petite portion)', calories: (220 * factor).round(), portion: '1 petit', proteins: 6, carbs: 38, fats: 6)],
    ];

    final lunchOptions = [
      [MealItem(name: 'Ojja merguez (légère)', calories: (320 * factor).round(), portion: '1 assiette', proteins: 18, carbs: 15, fats: 20), MealItem(name: 'Salade méchouia', calories: (90 * factor).round(), portion: '1 assiette', proteins: 3, carbs: 10, fats: 5), MealItem(name: 'Pain arabe', calories: (130 * factor).round(), portion: '½ galette', proteins: 4, carbs: 26, fats: 1)],
      [MealItem(name: 'Couscous légumes (sans viande grasse)', calories: (380 * factor).round(), portion: '1 assiette moyenne', proteins: 12, carbs: 65, fats: 8), MealItem(name: 'Salade tunisienne (tomate, concombre, harissa légère)', calories: (70 * factor).round(), portion: '1 assiette', proteins: 2, carbs: 10, fats: 3)],
      [MealItem(name: 'Poisson grillé (dorade ou pageot)', calories: (250 * factor).round(), portion: '200g', proteins: 38, carbs: 0, fats: 12), MealItem(name: 'Riz complet au cumin', calories: (180 * factor).round(), portion: '100g cuit', proteins: 4, carbs: 38, fats: 2), MealItem(name: 'Salade de carottes', calories: (80 * factor).round(), portion: '1 assiette', proteins: 2, carbs: 14, fats: 3)],
      [MealItem(name: 'Lablabi (pois chiches, peu d\'huile)', calories: (300 * factor).round(), portion: '1 bol', proteins: 14, carbs: 45, fats: 7), MealItem(name: 'Œuf dur', calories: (78 * factor).round(), portion: '1 œuf', proteins: 6, carbs: 1, fats: 5)],
      [MealItem(name: 'Salade de thon tunisienne (blankit)', calories: (280 * factor).round(), portion: '1 assiette', proteins: 22, carbs: 15, fats: 14), MealItem(name: 'Pain complet', calories: (130 * factor).round(), portion: '1 tranche épaisse', proteins: 5, carbs: 25, fats: 2)],
    ];

    final dinnerOptions = [
      [MealItem(name: 'Chorba frik (soupe au blé vert)', calories: (220 * factor).round(), portion: '1 grand bol', proteins: 12, carbs: 30, fats: 5), MealItem(name: 'Fromage blanc 0%', calories: (90 * factor).round(), portion: '150g', proteins: 12, carbs: 6, fats: 0)],
      [MealItem(name: 'Chakchouka légumes (sans œuf)', calories: (180 * factor).round(), portion: '1 assiette', proteins: 5, carbs: 22, fats: 8), MealItem(name: 'Pain arabe grillé', calories: (100 * factor).round(), portion: '½ galette', proteins: 3, carbs: 20, fats: 1)],
      [MealItem(name: 'Salade composée tunisienne (thon, olive, feve)', calories: (250 * factor).round(), portion: '1 assiette', proteins: 18, carbs: 18, fats: 12), MealItem(name: 'Yaourt nature', calories: (70 * factor).round(), portion: '125g', proteins: 5, carbs: 6, fats: 3)],
      [MealItem(name: 'Harira tunisienne légère (légumes, légumineuses)', calories: (200 * factor).round(), portion: '1 bol', proteins: 10, carbs: 28, fats: 4), MealItem(name: 'Salade de roquette et citron', calories: (40 * factor).round(), portion: '1 bol', proteins: 2, carbs: 4, fats: 2)],
    ];

    final snackOptions = [
      [MealItem(name: 'Grenade fraîche', calories: (65 * factor).round(), portion: '½ grenade', proteins: 1, carbs: 15, fats: 0)],
      [MealItem(name: 'Figues fraîches (x2)', calories: (80 * factor).round(), portion: '2 figues', proteins: 1, carbs: 19, fats: 0)],
      [MealItem(name: 'Amandes grillées sans sel', calories: (90 * factor).round(), portion: '20g (12 amandes)', proteins: 3, carbs: 3, fats: 8)],
      [MealItem(name: 'Lben (lait fermenté) + menthe', calories: (70 * factor).round(), portion: '200ml', proteins: 6, carbs: 7, fats: 2)],
      [MealItem(name: 'Pastèque fraîche', calories: (50 * factor).round(), portion: '300g', proteins: 1, carbs: 12, fats: 0)],
      [MealItem(name: 'Orange + quelques olives vertes', calories: (80 * factor).round(), portion: '1 orange + 5 olives', proteins: 1, carbs: 16, fats: 3)],
      [MealItem(name: 'Dattes (x2) + noix (x5)', calories: (120 * factor).round(), portion: 'petite portion', proteins: 2, carbs: 20, fats: 5)],
    ];

    return List.generate(7, (i) {
      final b = breakfastOptions[rng.nextInt(breakfastOptions.length)];
      final l = lunchOptions[rng.nextInt(lunchOptions.length)];
      final d = dinnerOptions[rng.nextInt(dinnerOptions.length)];
      final s = snackOptions[rng.nextInt(snackOptions.length)];
      final total = [...b, ...l, ...d, ...s].fold<int>(0, (sum, m) => sum + m.calories);
      return DayPlan(dayNumber: i + 1, dayName: dayNames[i], breakfast: b, lunch: l, dinner: d, snacks: s, totalCalories: total);
    });
  }

  static List<DayPlan> _getMuscleGainPlan(int targetCalories, int seed, List<String> dayNames) {
    final rng = Random(seed); final factor = targetCalories / 2800;
    final breakfastOptions = [
      [MealItem(name: 'Assiette de bsissa (farine orge+blé)', calories: (350*factor).round(), portion: '100g', proteins: 12, carbs: 60, fats: 8), MealItem(name: 'Lben entier', calories: (150*factor).round(), portion: '350ml', proteins: 10, carbs: 14, fats: 5), MealItem(name: 'Dattes (x5)', calories: (140*factor).round(), portion: '5 dattes', proteins: 1, carbs: 37, fats: 0)],
      [MealItem(name: 'Ojja simple (4 œufs, tomates, harissa)', calories: (480*factor).round(), portion: '1 grande assiette', proteins: 30, carbs: 15, fats: 30), MealItem(name: 'Pain arabe (1 galette)', calories: (260*factor).round(), portion: '1 galette', proteins: 9, carbs: 52, fats: 2), MealItem(name: 'Jus d\'orange pressé', calories: (110*factor).round(), portion: '250ml', proteins: 2, carbs: 26, fats: 0)],
      [MealItem(name: 'Rghaif (crêpe tunisienne feuilletée)', calories: (400*factor).round(), portion: '2 pièces', proteins: 10, carbs: 55, fats: 16), MealItem(name: 'Miel tunisien', calories: (90*factor).round(), portion: '2 c.à.s', proteins: 0, carbs: 24, fats: 0), MealItem(name: 'Café au lait + sucre', calories: (120*factor).round(), portion: '1 grand', proteins: 5, carbs: 15, fats: 4)],
    ];
    final lunchOptions = [
      [MealItem(name: 'Couscous agneau et légumes (portion généreuse)', calories: (700*factor).round(), portion: '1 grand plat', proteins: 45, carbs: 80, fats: 18), MealItem(name: 'Lben', calories: (100*factor).round(), portion: '250ml', proteins: 7, carbs: 10, fats: 3)],
      [MealItem(name: 'Merguez grillées (x4)', calories: (480*factor).round(), portion: '4 merguez', proteins: 28, carbs: 2, fats: 40), MealItem(name: 'Frites maison', calories: (350*factor).round(), portion: '200g', proteins: 4, carbs: 45, fats: 18), MealItem(name: 'Salade tunisienne', calories: (100*factor).round(), portion: '1 assiette', proteins: 3, carbs: 10, fats: 6)],
      [MealItem(name: 'Tagine de veau aux olives', calories: (550*factor).round(), portion: '1 assiette', proteins: 42, carbs: 15, fats: 35), MealItem(name: 'Riz blanc vapeur', calories: (260*factor).round(), portion: '200g cuit', proteins: 5, carbs: 56, fats: 1), MealItem(name: 'Pain arabe', calories: (130*factor).round(), portion: '½ galette', proteins: 4, carbs: 26, fats: 1)],
      [MealItem(name: 'Brik au thon (x3)', calories: (450*factor).round(), portion: '3 briks', proteins: 24, carbs: 36, fats: 22), MealItem(name: 'Salade mechouia', calories: (120*factor).round(), portion: '1 assiette', proteins: 3, carbs: 12, fats: 7), MealItem(name: 'Riz pilaf', calories: (220*factor).round(), portion: '150g', proteins: 4, carbs: 46, fats: 3)],
    ];
    final dinnerOptions = [
      [MealItem(name: 'Kafteji (légumes frits + œuf)', calories: (400*factor).round(), portion: '1 assiette', proteins: 14, carbs: 35, fats: 24), MealItem(name: 'Pain complet', calories: (200*factor).round(), portion: '2 tranches', proteins: 8, carbs: 38, fats: 3), MealItem(name: 'Yaourt entier + miel', calories: (180*factor).round(), portion: '200g', proteins: 8, carbs: 22, fats: 7)],
      [MealItem(name: 'Pâtes au thon et tomates (style tunisien)', calories: (520*factor).round(), portion: '1 grand plat', proteins: 28, carbs: 65, fats: 14), MealItem(name: 'Fromage fondu (x2)', calories: (140*factor).round(), portion: '2 portions', proteins: 8, carbs: 4, fats: 10)],
      [MealItem(name: 'Poulet rôti au cumin et citron', calories: (450*factor).round(), portion: 'demi poulet', proteins: 55, carbs: 5, fats: 22), MealItem(name: 'Couscous nature', calories: (280*factor).round(), portion: '200g cuit', proteins: 9, carbs: 58, fats: 2), MealItem(name: 'Salade de concombre au yaourt', calories: (80*factor).round(), portion: '1 bol', proteins: 4, carbs: 8, fats: 3)],
    ];
    final snackOptions = [
      [MealItem(name: 'Sandwich thon-harissa', calories: (350*factor).round(), portion: '1 baguette', proteins: 20, carbs: 40, fats: 12)],
      [MealItem(name: 'Lben + bsissa', calories: (280*factor).round(), portion: '1 verre + 50g', proteins: 14, carbs: 42, fats: 6)],
      [MealItem(name: 'Dattes (x6) + fromage', calories: (280*factor).round(), portion: 'petite assiette', proteins: 8, carbs: 42, fats: 8)],
      [MealItem(name: 'Pain + huile d\'olive + fromage kiri (x3)', calories: (320*factor).round(), portion: '1 tranche + garnitures', proteins: 10, carbs: 30, fats: 16)],
    ];
    return List.generate(7, (i) { final b=breakfastOptions[rng.nextInt(4)], l=lunchOptions[rng.nextInt(4)], d=dinnerOptions[rng.nextInt(3)], s=snackOptions[rng.nextInt(4)]; return DayPlan(dayNumber:i+1, dayName:dayNames[i], breakfast:b, lunch:l, dinner:d, snacks:s, totalCalories:[...b,...l,...d,...s].fold(0,(sum,m)=>sum+m.calories)); });
  }

  static List<DayPlan> _getMaintenancePlan(int targetCalories, int seed, List<String> dayNames) {
    final rng = Random(seed); final factor = targetCalories / 2000;
    final breakfastOptions = [
      [MealItem(name: 'Thé à la menthe + sucre', calories: (50*factor).round(), portion: '1 verre', proteins: 0, carbs: 12, fats: 0), MealItem(name: 'Pain blanc + beurre + confiture', calories: (280*factor).round(), portion: '2 tranches', proteins: 6, carbs: 45, fats: 9)],
      [MealItem(name: 'Lben + muesli maison', calories: (320*factor).round(), portion: '1 bol', proteins: 12, carbs: 50, fats: 7), MealItem(name: 'Figues fraîches ou sèches (x3)', calories: (100*factor).round(), portion: '3 figues', proteins: 1, carbs: 24, fats: 0)],
      [MealItem(name: 'Œufs au plat (x2) + tomates grillées', calories: (220*factor).round(), portion: '2 œufs', proteins: 14, carbs: 8, fats: 15), MealItem(name: 'Pain arabe', calories: (130*factor).round(), portion: '½ galette', proteins: 4, carbs: 26, fats: 1), MealItem(name: 'Café tunisien', calories: (30*factor).round(), portion: '1 tasse', proteins: 0, carbs: 5, fats: 1)],
      [MealItem(name: 'Smoothie banane-lben-miel', calories: (280*factor).round(), portion: '300ml', proteins: 8, carbs: 50, fats: 4), MealItem(name: 'Crackers complets + fromage', calories: (150*factor).round(), portion: '4 crackers', proteins: 6, carbs: 18, fats: 7)],
    ];
    final lunchOptions = [
      [MealItem(name: 'Couscous poulet et légumes', calories: (550*factor).round(), portion: '1 assiette', proteins: 35, carbs: 70, fats: 12), MealItem(name: 'Salade tunisienne', calories: (80*factor).round(), portion: '1 petite assiette', proteins: 2, carbs: 8, fats: 5)],
      [MealItem(name: 'Tajine de kefta (boulettes viande hachée)', calories: (420*factor).round(), portion: '1 assiette', proteins: 30, carbs: 20, fats: 25), MealItem(name: 'Riz basmati', calories: (200*factor).round(), portion: '150g cuit', proteins: 4, carbs: 44, fats: 1), MealItem(name: 'Salade de carottes cuites au cumin', calories: (80*factor).round(), portion: '1 assiette', proteins: 1, carbs: 14, fats: 3)],
      [MealItem(name: 'Salade nicoise à la tunisienne', calories: (380*factor).round(), portion: '1 grand bol', proteins: 28, carbs: 20, fats: 20), MealItem(name: 'Pain complet', calories: (130*factor).round(), portion: '1 tranche', proteins: 5, carbs: 25, fats: 2)],
      [MealItem(name: 'Poulet grillé aux épices tunisiennes', calories: (340*factor).round(), portion: '200g', proteins: 42, carbs: 5, fats: 16), MealItem(name: 'Pommes de terre vapeur', calories: (180*factor).round(), portion: '200g', proteins: 4, carbs: 38, fats: 0), MealItem(name: 'Salade cuite (épinards, ail)', calories: (80*factor).round(), portion: '1 bol', proteins: 3, carbs: 8, fats: 4)],
      [MealItem(name: 'Lablabi complet (œuf, câpres, harissa)', calories: (380*factor).round(), portion: '1 grand bol', proteins: 18, carbs: 50, fats: 12), MealItem(name: 'Pain rassis', calories: (80*factor).round(), portion: '50g', proteins: 3, carbs: 16, fats: 1)],
    ];
    final dinnerOptions = [
      [MealItem(name: 'Chorba frik (soupe orge + poulet)', calories: (280*factor).round(), portion: '1 grand bol', proteins: 18, carbs: 35, fats: 6), MealItem(name: 'Yaourt au lait entier', calories: (100*factor).round(), portion: '150g', proteins: 6, carbs: 8, fats: 5)],
      [MealItem(name: 'Chakchouka œufs et poivrons', calories: (300*factor).round(), portion: '1 assiette', proteins: 16, carbs: 20, fats: 18), MealItem(name: 'Pain complet', calories: (130*factor).round(), portion: '1 tranche', proteins: 5, carbs: 25, fats: 2)],
      [MealItem(name: 'Pâtes à la sauce tomate fraîche et harissa', calories: (380*factor).round(), portion: '1 assiette', proteins: 13, carbs: 68, fats: 6), MealItem(name: 'Parmesan râpé', calories: (60*factor).round(), portion: '15g', proteins: 5, carbs: 0, fats: 4)],
      [MealItem(name: 'Salade de poulpes à l\'huile d\'olive et citron', calories: (200*factor).round(), portion: '1 assiette', proteins: 22, carbs: 5, fats: 10), MealItem(name: 'Pain arabe + olives', calories: (180*factor).round(), portion: '½ galette + 10 olives', proteins: 4, carbs: 28, fats: 8)],
    ];
    final snackOptions = [
      [MealItem(name: 'Pastèque + menthe', calories: (60*factor).round(), portion: '300g', proteins: 1, carbs: 14, fats: 0)],
      [MealItem(name: 'Grenade + quelques amandes', calories: (100*factor).round(), portion: '½ grenade + 10 amandes', proteins: 3, carbs: 18, fats: 5)],
      [MealItem(name: 'Thé + baklawa (1 pièce petite)', calories: (120*factor).round(), portion: '1 pièce', proteins: 2, carbs: 14, fats: 7)],
      [MealItem(name: 'Dattes + noix', calories: (110*factor).round(), portion: '3 dattes + 3 noix', proteins: 2, carbs: 22, fats: 5)],
      [MealItem(name: 'Lben + biscuits nature', calories: (140*factor).round(), portion: '200ml + 3 biscuits', proteins: 6, carbs: 20, fats: 4)],
      [MealItem(name: 'Kumquat ou clémentine (x3)', calories: (70*factor).round(), portion: '3 fruits', proteins: 1, carbs: 16, fats: 0)],
    ];
    return List.generate(7, (i) { final b=breakfastOptions[rng.nextInt(4)], l=lunchOptions[rng.nextInt(5)], d=dinnerOptions[rng.nextInt(4)], s=snackOptions[rng.nextInt(6)]; return DayPlan(dayNumber:i+1, dayName:dayNames[i], breakfast:b, lunch:l, dinner:d, snacks:s, totalCalories:[...b,...l,...d,...s].fold(0,(sum,m)=>sum+m.calories)); });
  }

  static List<DayPlan> _applyHealthRestrictions(List<DayPlan> days, HealthProfile healthProfile) {
    final allergies = healthProfile.allergies.map((a) => a.toLowerCase()).toList();
    final condition = healthProfile.condition;
    return days.map((day) => DayPlan(dayNumber: day.dayNumber, dayName: day.dayName, breakfast: _filterMeals(day.breakfast, condition, allergies), lunch: _filterMeals(day.lunch, condition, allergies), dinner: _filterMeals(day.dinner, condition, allergies), snacks: _filterMeals(day.snacks, condition, allergies), totalCalories: day.totalCalories)).toList();
  }

  static List<MealItem> _filterMeals(List<MealItem> meals, String? condition, List<String> allergies) {
    return meals.where((meal) {
      final name = meal.name.toLowerCase();
      if (condition == 'diabetes') { if (name.contains('sucre')||name.contains('confiture')||name.contains('miel')||name.contains('baklawa')||name.contains('biscuit')) return false; }
      if (condition == 'hypertension') { if (name.contains('sel')||name.contains('merguez')||name.contains('harissa')||name.contains('frites')) return false; }
      for (final allergy in allergies) {
        if (allergy == 'gluten' && (name.contains('pain')||name.contains('pâtes')||name.contains('bsissa')||name.contains('couscous')||name.contains('semoule')||name.contains('mlawi')||name.contains('rghaif')||name.contains('crackers'))) return false;
        if (allergy == 'lactose' && (name.contains('lben')||name.contains('lait')||name.contains('yaourt')||name.contains('fromage')||name.contains('beurre'))) return false;
        if (name.contains(allergy)) return false;
      }
      return true;
    }).toList();
  }
}