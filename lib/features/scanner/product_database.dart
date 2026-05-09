class ProductDatabase {
  static Map<String, ProductInfo> products = {
    "123456": ProductInfo("Pizza Margherita", 250, 12, 8, 30),
    "987654": ProductInfo("Salade César", 120, 8, 5, 10),
    "5449000214911": ProductInfo("Coca-Cola", 140, 0, 0, 35),
    "7622210441000": ProductInfo("Yaourt Nature", 59, 3.5, 3.2, 4.8),
    "3017620422001": ProductInfo("Nutella", 539, 6, 31, 57),
    "5900950123456": ProductInfo("Pain de mie", 265, 8, 3, 48),
    "5000112541234": ProductInfo("KitKat", 524, 6, 28, 62),
    "7613034500012": ProductInfo("Eau minérale", 0, 0, 0, 0),
    "4008400281234": ProductInfo("Pomme Golden", 52, 0.3, 0.2, 14),
    "5411188123456": ProductInfo("Banane", 89, 1.1, 0.3, 23),
  };

  static ProductInfo? getProduct(String code) {
    return products[code];
  }

  static int getCalories(String code) {
    return products[code]?.calories ?? 200;
  }

  static String getProductName(String code) {
    return products[code]?.name ?? "Produit inconnu";
  }
}

class ProductInfo {
  final String name;
  final int calories;
  final double proteins;
  final double fats;
  final double carbs;

  ProductInfo(this.name, this.calories, this.proteins, this.fats, this.carbs);
}