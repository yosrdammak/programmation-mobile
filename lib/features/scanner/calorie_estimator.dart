// lib/features/scanner/calorie_estimator.dart

class CalorieEstimator {
  static Map<String, int> foodDatabase = {

    // ===================== FRUITS =====================
    "pomme": 52, "apple": 52, "تفاح": 52, "تفاحة": 52,
    "banane": 89, "banana": 89, "موز": 89, "موزة": 89,
    "orange": 47, "برتقال": 47, "برتقالة": 47,
    "fraise": 32, "strawberry": 32, "فراولة": 32,
    "raisin": 69, "grape": 69, "عنب": 69,
    "pastèque": 30, "watermelon": 30, "دلاع": 30, "بطيخ": 30,
    "melon": 34,
    "ananas": 50, "pineapple": 50, "أناناس": 50,
    "mangue": 60, "mango": 60, "مانجو": 60,
    "kiwi": 61, "كيوي": 61,
    "poire": 57, "pear": 57, "كمثرى": 57,
    "pêche": 39, "peach": 39, "خوخ": 39,
    "figue": 74, "fig": 74, "تين": 74, "كرموص": 74,
    "grenade": 63, "pomegranate": 63, "رمان": 63,
    "datte": 282, "date": 282, "تمر": 282, "تمرة": 282,
    "citron": 29, "lemon": 29, "ليمون": 29,
    "avocat": 160, "avocado": 160, "أفوكادو": 160,

    // ===================== LEGUMES =====================
    "salade": 15, "salad": 15, "سلطة": 15,
    "tomate": 18, "tomato": 18, "طماطم": 18,
    "concombre": 15, "cucumber": 15, "خيار": 15,
    "carotte": 41, "carrot": 41, "جزر": 41,
    "brocoli": 34, "broccoli": 34, "بروكلي": 34,
    "épinard": 23, "spinach": 23, "سبانخ": 23,
    "poivron": 31, "pepper": 31, "فلفل": 31,
    "courgette": 17, "zucchini": 17, "قرعة": 17,
    "aubergine": 25, "eggplant": 25, "باذنجان": 25,
    "oignon": 40, "onion": 40, "بصل": 40,
    "pomme de terre": 77, "potato": 77, "بطاطا": 77,
    "champignon": 22, "mushroom": 22, "فطر": 22,

    // ===================== PROTEINES =====================
    "poulet": 165, "chicken": 165, "دجاج": 165,
    "boeuf": 250, "beef": 250, "لحم بقر": 250,
    "agneau": 250, "lamb": 250, "لحم خروف": 250,
    "poisson": 120, "fish": 120, "سمك": 120,
    "thon": 184, "tuna": 184, "تون": 184,
    "sardine": 208, "سردين": 208,
    "crevette": 99, "shrimp": 99, "قمرون": 99,
    "oeuf": 70, "egg": 70, "بيض": 70, // ✅ par unité

    // ===================== FECULENTS =====================
    "riz": 130, "rice": 130, "روز": 130,
    "pâtes": 131, "pasta": 131, "مقرونة": 131,
    "pain": 265, "bread": 265, "خبز": 265,
    "couscous": 180, "كسكسي": 180, // ✅ corrigé (cuit)
    "frites": 312, "fries": 312,

    // ===================== LAITIERS =====================
    "lait": 42, "milk": 42, "حليب": 42,
    "yaourt": 59, "yogurt": 59, "ياغورت": 59,
    "fromage": 402, "cheese": 402, "جبن": 402,
    "beurre": 717, "butter": 717,

    // ===================== MATIERES GRASSES =====================
    "huile": 884, "oil": 884, "زيت": 884,
    "huile d'olive": 884, "olive oil": 884, "زيت زيتون": 884,

    // ===================== SUCRE =====================
    "sucre": 387, "sugar": 387, "سكر": 387,
    "miel": 304, "honey": 304, "عسل": 304,

    // ===================== FAST FOOD =====================
    "pizza": 266, "بيتزا": 266,
    "burger": 295, "hamburger": 295, "برغر": 295,
    "sandwich": 250, "ساندويتش": 250,

    // ===================== BOISSONS =====================
    "café": 2, "coffee": 2, "قهوة": 2,
    "thé": 1, "tea": 1, "شاي": 1,
    "jus": 45, "juice": 45, "عصير": 45,
    "eau": 0, "water": 0, "ماء": 0,

    // ===================== PLATS =====================
    "ojja": 280, "عجة": 280,
    "brik": 200, "بريك": 200,
    "chorba": 220, "شربة": 220,
    "lablabi": 300, "لبلابي": 300,
  };

  // =====================================================
  // 🔥 CALORIE ESTIMATION
  // =====================================================

  static int estimateCalories(List<String> labels) {
    if (labels.isEmpty) return 0;

    for (var label in labels) {
      String word = label.toLowerCase().trim();

      // exact match
      if (foodDatabase.containsKey(word)) {
        return foodDatabase[word]!;
      }

      // contains match
      for (var entry in foodDatabase.entries) {
        if (word.contains(entry.key) || entry.key.contains(word)) {
          return entry.value;
        }
      }
    }

    // =====================================================
    // 🔥 SMART FALLBACK (AMÉLIORÉ)
    // =====================================================

    bool hasVegetable = labels.any((l) =>
    l.toLowerCase().contains('vegetable') ||
        l.toLowerCase().contains('légume') ||
        l.contains('خضرة'));

    bool hasFruit = labels.any((l) =>
    l.toLowerCase().contains('fruit') ||
        l.contains('فواكه'));

    bool hasFood = labels.any((l) =>
    l.toLowerCase().contains('food') ||
        l.contains('طعام') ||
        l.contains('اكل'));

    bool hasMeat = labels.any((l) =>
    l.toLowerCase().contains('meat') ||
        l.toLowerCase().contains('viande') ||
        l.contains('لحم'));

    bool hasBread = labels.any((l) =>
    l.toLowerCase().contains('bread') ||
        l.contains('خبز'));

    // ✅ logique améliorée (ordre important)
    if (hasMeat && hasBread) return 350;        // sandwich / burger
    if (hasVegetable && hasMeat) return 300;   // plat équilibré
    if (hasVegetable && hasFruit) return 120;  // salade mixte
    if (hasFruit) return 80;                  // fruits
    if (hasVegetable) return 60;              // légumes
    if (hasFood) return 250;                  // plat générique

    return 0;
  }

  // =====================================================
  // 🔥 AUTOCOMPLETE (IMPORTANT POUR TON UI)
  // =====================================================

  static List<String> searchFoods(String query) {
    if (query.isEmpty) return [];

    query = query.toLowerCase();

    return foodDatabase.keys
        .where((food) => food.contains(query))
        .toSet() // éviter doublons
        .take(10)
        .toList();
  }

  // =====================================================
  // 🔥 CATEGORIE NUTRITION
  // =====================================================

  static String getNutritionCategory(int calories) {
    if (calories <= 50) return "Très léger 🥗";
    if (calories <= 150) return "Léger ✅";
    if (calories <= 300) return "Modéré ⚠️";
    if (calories <= 500) return "Élevé 🔥";
    return "Très élevé 💥";
  }
}