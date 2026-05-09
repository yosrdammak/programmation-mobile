import 'package:google_mlkit_barcode_scanning/google_mlkit_barcode_scanning.dart';

class BarcodeService {
  BarcodeScanner? _scanner;

  BarcodeScanner get scanner {
    _scanner ??= BarcodeScanner(
      formats: [
        BarcodeFormat.ean8,
        BarcodeFormat.ean13,
        BarcodeFormat.upca,
        BarcodeFormat.upce,
        BarcodeFormat.qrCode,
        BarcodeFormat.code39,
        BarcodeFormat.code93,
        BarcodeFormat.code128,
      ],
    );
    return _scanner!;
  }

  Future<String?> scanBarcode(InputImage image) async {
    try {
      final barcodes = await scanner.processImage(image);
      if (barcodes.isNotEmpty) {
        return barcodes.first.rawValue;
      }
      return null;
    } catch (e) {
      print('Erreur scan code-barres: $e');
      return null;
    }
  }

  void dispose() {
    _scanner?.close();
    _scanner = null;
  }
}