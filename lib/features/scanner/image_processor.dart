// lib/services/mlkit_service.dart

import 'package:google_mlkit_image_labeling/google_mlkit_image_labeling.dart';

class MLKitService {
  ImageLabeler? _labeler;

  ImageLabeler get labeler {
    _labeler ??= ImageLabeler(
      options: ImageLabelerOptions(
        confidenceThreshold: 0.5, // ✅ Réduit de 0.7 à 0.5 pour détecter plus d'aliments
      ),
    );
    return _labeler!;
  }

  Future<List<ImageLabel>> processImage(InputImage image) async {
    try {
      final labels = await labeler.processImage(image);

      // ✅ Log pour déboguer
      for (var label in labels) {
        print('🔍 ML Kit détecté: ${label.label} (confiance: ${(label.confidence * 100).toStringAsFixed(1)}%)');
      }

      return labels;
    } catch (e) {
      print('❌ Erreur ML Kit: $e');
      return [];
    }
  }

  void dispose() {
    _labeler?.close();
    _labeler = null;
  }
}