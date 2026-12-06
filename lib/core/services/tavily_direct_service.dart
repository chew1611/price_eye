import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

import '../config/api_keys.dart';

/// Tavily Search API wrapper for finding shop listings/prices.
///
/// Calls `https://api.tavily.com/search` directly from the Flutter app.
class TavilyDirectService {
  /// Search Tavily for product listings.
  ///
  /// Returns a list of result maps with title, url, content, published_date, score.
  Future<List<Map<String, dynamic>>> search({
    required String query,
  }) async {
    final key = ApiKeys.tavilyKey;
    if (key == 'your_tavily_api_key_here') {
      throw const ApiException(
        'Tavily API key not configured. Pass --dart-define=TAVILY_API_KEY=your_key '
        'or set it in ApiKeys.',
      );
    }

    final uri = Uri.parse('https://api.tavily.com/search');
    final response = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'api_key': key,
        'query': query,
        'search_depth': 'advanced',
        'include_answer': false,
        'max_results': 10,
      }),
    ).timeout(const Duration(seconds: 30));

    if (response.statusCode != 200) {
      final body = response.body;
      throw ApiException(
        'Tavily API request failed (${response.statusCode}): $body',
      );
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final results = data['results'] as List<dynamic>? ?? [];

    return results
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList(growable: false);
  }
}

/// Exception thrown when an API call fails.
class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});
  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}