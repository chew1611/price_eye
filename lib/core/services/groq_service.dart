import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

import 'package:testing/core/config/api_keys.dart';

/// Groq Vision API wrapper for product identification.
///
/// Calls `https://api.groq.com/openai/v1/chat/completions` with the
/// `meta-llama/llama-4-scout-17b-16e-instruct` model.
class GroqService {
  /// Private constructor - use [identifyProduct] for all operations.
  GroqService._();

  /// Create a [GroqService] instance.
  factory GroqService() => GroqService._();

  /// Base URL for the Groq Chat Completions API.
  static const groqUrl = 'https://api.groq.com/openai/v1/chat/completions';
  static const groqModel = 'meta-llama/llama-4-scout-16e-instruct';

  /// Identify a product from an image using Groq's vision model.
  ///
  /// Returns a map with keys: brand, product_name, model, capacity, confidence.
  static Future<Map<String, String>> identifyProduct({
    required Uint8List imageBytes,
    required String mimeType,
    String userMessage = '',
  }) async {
    final key = ApiKeys.groqKey;
    if (key == 'your_groq_api_key_here') {
      throw GroqApiException(
        'Groq API key not configured. Pass --dart-define=GROQ_API_KEY=your_key '
        'or set it in ApiKeys.',
      );
    }

    final uri = Uri.parse(groqUrl);
    final request = http.Request('POST', uri)
      ..headers.addAll({
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $key',
      })
      ..body = jsonEncode({
        'model': groqModel,
        'messages': [
          {
            'role': 'user',
            'content': [
              {'type': 'text', 'text': _identifyPrompt(userMessage)},
              {
                'type': 'image_url',
                'image_url': {
                  'url': 'data:$mimeType;base64,${base64Encode(imageBytes)}',
                },
              },
            ],
          },
        ],
        'temperature': 0.1,
        'max_tokens': 300,
      });

    final response = await request.send().timeout(const Duration(seconds: 30));
    final responseBody = await response.stream.bytesToString();

    if (response.statusCode != 200) {
      throw GroqApiException(
        'Groq API request failed (${response.statusCode}): $responseBody',
      );
    }

    final responseData = await jsonDecode(responseBody) as Map<String, dynamic>;
    final choice = responseData['choices']?[0]?['message']?['content'] as String?;
    if (choice == null || choice.isEmpty) {
      throw GroqApiException(
        'Groq response was empty or malformed.',
      );
    }

    final product = _parseProductResponse(choice);
    return product;
  }

  /// The system prompt used for product identification.
  static String _identifyPrompt([String? userMessage]) {
    final basePrompt =
        '''You identify products from a photo for a price comparison app.
Return ONLY a JSON object with exactly these keys:
{
  "brand": "the manufacturer/brand, or an empty string",
  "product_name": "the product name without the brand, or an empty string",
  "model": "the model number printed on the product or packaging, or an empty string",
  "capacity": "storage/size such as 128GB when clearly visible, or an empty string",
  "confidence": "high, medium, or low"
}
Do not invent a model number. If the photo is unclear, use empty strings and set confidence to "low".''';

    return userMessage != null && userMessage.isNotEmpty
        ? '$basePrompt\n\nThe user added: $userMessage'
        : basePrompt;
  }

  /// Parse the Groq response text into a {brand, product_name, model, capacity, confidence} map.
  static Map<String, String> _parseProductResponse(String text) {
    // Strip code fences if present
    var clean = text
        .replaceFirst(RegExp(r'```(?:json)?\s*'), '')
        .replaceFirst(RegExp(r'\s*```$'), '')
        .trim();

    // Try to find the first JSON object
    final firstBrace = clean.indexOf('{');
    final lastBrace = clean.lastIndexOf('}');
    if (firstBrace != -1 && lastBrace > firstBrace) {
      clean = clean.substring(firstBrace, lastBrace + 1);
    }

    Map<String, dynamic> parsed;
    try {
      parsed = jsonDecode(clean) as Map<String, dynamic>;
    } catch (_) {
      // Fallback: try extracting with regex
      final brandMatch = RegExp(r'"brand"\s*:\s*"([^"]*)"').firstMatch(clean);
      final brand = brandMatch != null ? brandMatch.group(1)!.trim() : '';

      final pNameRegex = r'"product_name"\s*:\s*"([^"]*)"';
      final pNameMatch = RegExp(pNameRegex).firstMatch(clean);
      final productName = pNameMatch != null ? pNameMatch.group(1)!.trim() : '';

      final modelRegex = r'"model"\s*:\s*"([^"]*)"';
      final modelMatch = RegExp(modelRegex).firstMatch(clean);
      final model = modelMatch != null ? modelMatch.group(1)!.trim() : '';

      final capacityRegex = r'"capacity"\s*:\s*"([^"]*)"';
      final capacityMatch = RegExp(capacityRegex).firstMatch(clean);
      final capacity = capacityMatch != null ? capacityMatch.group(1)!.trim() : '';

      final confidenceRegex = r'"confidence"\s*:\s*"([^"]*)"';
      final confidenceMatch = RegExp(confidenceRegex).firstMatch(clean);
      final confidence =
          confidenceMatch != null ? confidenceMatch.group(1)!.trim() : 'medium';

      return {
        'brand': brand,
        'product_name': productName,
        'model': model,
        'capacity': capacity,
        'confidence': confidence,
      };
    }

    return {
      'brand': parsed['brand'] ?? '',
      'product_name': parsed['product_name'] ?? '',
      'model': parsed['model'] ?? '',
      'capacity': parsed['capacity'] ?? '',
      'confidence': parsed['confidence'] ?? 'medium',
    };
  }
}

/// Groq API exception thrown when an API call fails.
class GroqApiException implements Exception {
  const GroqApiException(this.message, {this.statusCode});
  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}