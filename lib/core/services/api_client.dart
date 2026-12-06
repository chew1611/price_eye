import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

/// A user-facing error returned by the PriceEye Worker (or by the network).
class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  /// True for rate-limit/quota failures so the UI can show a friendlier hint.
  bool get isRateLimit {
    if (statusCode == 429) return true;
    final lower = message.toLowerCase();
    return lower.contains('quota') || lower.contains('rate limit');
  }

  @override
  String toString() => message;
}

/// Small JSON client shared by every service.
///
/// The Gemini and Tavily keys never reach the app; this client only talks to
/// the PriceEye Cloudflare Worker.
class ApiClient {
  ApiClient({required String baseUrl, http.Client? client})
    : _baseUrl = _withoutTrailingSlash(baseUrl),
      _client = client ?? http.Client();

  static const Duration _timeout = Duration(seconds: 30);

  final String _baseUrl;
  final http.Client _client;

  String get baseUrl => _baseUrl;

  Future<Map<String, dynamic>> getJson(String path) {
    return _send(() => _client.get(_uri(path)));
  }

  Future<Map<String, dynamic>> postJson(
    String path,
    Map<String, dynamic> body,
  ) {
    return _send(
      () => _client.post(
        _uri(path),
        headers: const {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      ),
    );
  }

  Future<Map<String, dynamic>> _send(
    Future<http.Response> Function() request,
  ) async {
    late http.Response response;
    try {
      response = await request().timeout(_timeout);
    } on TimeoutException {
      throw ApiException(
        'The PriceEye server at $_baseUrl took too long to respond. '
        'Check the server URL in Settings.',
      );
    } on http.ClientException {
      throw ApiException(
        'Could not reach the PriceEye server at $_baseUrl. '
        'Check your connection and the server URL in Settings.',
      );
    }

    return _decode(response);
  }

  Map<String, dynamic> _decode(http.Response response) {
    Map<String, dynamic>? data;
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        data = decoded;
      } else if (decoded is Map) {
        data = decoded.map((key, value) => MapEntry(key.toString(), value));
      }
    } on FormatException {
      data = null;
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (data != null) return data;
      throw ApiException(
        'The PriceEye server returned an invalid response.',
        statusCode: response.statusCode,
      );
    }

    final serverError = data?['error'];
    final String message;
    if (serverError is String && serverError.trim().isNotEmpty) {
      message = serverError.trim();
    } else if (response.statusCode == 404) {
      message =
          'The requested PriceEye service was not found. Check the Worker URL.';
    } else if (response.statusCode == 429) {
      message = 'PriceEye is busy right now. Please try again in a moment.';
    } else {
      message =
          'The PriceEye server returned an error (${response.statusCode}).';
    }

    throw ApiException(message, statusCode: response.statusCode);
  }

  Uri _uri(String path) {
    final normalized = path.startsWith('/') ? path : '/$path';
    return Uri.parse('$_baseUrl$normalized');
  }

  static String _withoutTrailingSlash(String value) {
    var result = value.trim();
    while (result.endsWith('/')) {
      result = result.substring(0, result.length - 1);
    }
    return result;
  }
}
