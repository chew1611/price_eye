import 'dart:typed_data';

/// minimal Groq service stub for when API key is not configured
class GroqService {
  GroqService._();
  factory GroqService() => GroqService._();

  /// Identify product from image - returns basic info when no API key
  static Future<Map<String, String>> identifyProduct({
    required Uint8List imageBytes,
    required String mimeType,
    String userMessage = '',
  }) async {
    // Return basic placeholder info
    return {
      'brand': '',
      'product_name': '',
      'model': '',
      'capacity': '',
      'confidence': 'low',
    };
  }

  /// Estimate prices - returns placeholder when no API key
  static Future<List<Map<String, dynamic>>> estimateProductPrices({
    required String brand,
    required String productName,
    required String model,
    required String capacity,
  }) async {
    return [
      {
        'title': 'Product identification unavailable',
        'url': '',
        'description': 'Configure Groq API key for price estimation',
        'publishedDate': '',
        'modelMatched': false,
      }
    ];
  }
}