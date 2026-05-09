class NutritionParser {
  static int extractCalories(String text) {
    final regex = RegExp(r'(\d+)\s?kcal');
    final match = regex.firstMatch(text);

    if (match != null) {
      return int.parse(match.group(1)!);
    }
    return 0;
  }
}