import 'dart:convert';
import 'dart:io';

import 'api_client.dart';

/// Sends a product photo to the Worker, which calls Gemini.
class GeminiService {
  GeminiService({required ApiClient api}) : _api = api;

  final ApiClient _api;

  Future<Map<String, dynamic>> identifyProduct({
    required String imagePath,
    String userMessage = '',
  }) async {
    final file = File(imagePath);
    if (!await file.exists()) {
      throw const ApiException(
        'The selected image could not be read. Please choose another photo.',
      );
    }

    final bytes = await file.readAsBytes();
    if (bytes.isEmpty) {
      throw const ApiException(
        'The selected image is empty. Please choose another photo.',
      );
    }

    return _api.postJson('/identify', {
      'imageBase64': base64Encode(bytes),
      'mimeType': mimeTypeForPath(imagePath),
      'userMessage': userMessage,
    });
  }

  /// Best-effort MIME type lookup for the formats image_picker can return.
  static String mimeTypeForPath(String path) {
    final lower = path.toLowerCase();
    if (lower.endsWith('.jpg') || lower.endsWith('.jpeg')) {
      return 'image/jpeg';
    }
    if (lower.endsWith('.webp')) return 'image/webp';
    if (lower.endsWith('.heic')) return 'image/heic';
    if (lower.endsWith('.heif')) return 'image/heif';
    if (lower.endsWith('.gif')) return 'image/gif';
    return 'image/png';
  }
}
