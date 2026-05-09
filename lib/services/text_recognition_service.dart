import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

class TextRecognitionService {
  TextRecognizer? _recognizer;

  TextRecognizer get recognizer {
    _recognizer ??= TextRecognizer(
      script: TextRecognitionScript.latin,
    );
    return _recognizer!;
  }

  Future<String> extractText(InputImage image) async {
    try {
      final result = await recognizer.processImage(image);
      return _cleanText(result.text);
    } catch (e) {
      print('Erreur reconnaissance texte: $e');
      return '';
    }
  }

  String _cleanText(String text) {
    // Nettoyer le texte
    text = text.replaceAll(RegExp(r'[^\w\s\-\:\(\)\.]'), ' ');
    text = text.replaceAll(RegExp(r'\s+'), ' ');
    return text.trim();
  }

  // Extraire les informations nutritionnelles du texte
  static Map<String, dynamic> extractNutritionInfo(String text) {
    Map<String, dynamic> info = {};

    // Extraire les calories
    final calRegex = RegExp(r'(\d+)\s?kcal', caseSensitive: false);
    final calMatch = calRegex.firstMatch(text);
    if (calMatch != null) {
      info['calories'] = int.parse(calMatch.group(1)!);
    }

    // Extraire les protéines
    final proteinRegex = RegExp(r'(\d+)\s?g?\s?protéines?', caseSensitive: false);
    final proteinMatch = proteinRegex.firstMatch(text);
    if (proteinMatch != null) {
      info['proteins'] = int.parse(proteinMatch.group(1)!);
    }

    // Extraire les lipides
    final fatRegex = RegExp(r'(\d+)\s?g?\s?lipides?|matières grasses', caseSensitive: false);
    final fatMatch = fatRegex.firstMatch(text);
    if (fatMatch != null) {
      info['fats'] = int.parse(fatMatch.group(1)!);
    }

    // Extraire les glucides
    final carbsRegex = RegExp(r'(\d+)\s?g?\s?glucides?', caseSensitive: false);
    final carbsMatch = carbsRegex.firstMatch(text);
    if (carbsMatch != null) {
      info['carbs'] = int.parse(carbsMatch.group(1)!);
    }

    return info;
  }

  void dispose() {
    _recognizer?.close();
    _recognizer = null;
  }
}