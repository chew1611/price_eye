import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

import '../config/api_keys.dart';

/// USD / MMK exchange rate fetcher from open.er-api.com.
///
/// Calls `https://open.er-api.com/v6/latest/USD` directly from the Flutter app.
class ExchangeRateDirectService {
  /// Fetch the latest USD → MMK exchange rate.
  ///
  /// Returns an [ExchangeRate] object, or throws [ApiException] on failure.
  static Future<ExchangeRate> fetch() async {
    final response = await http
        .get(Uri.parse('https://open.er-api.com/v6/latest/USD'))
        .timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw ApiException(
        'Exchange rate service failed (${response.statusCode}).',
      );
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final rates = data['rates'] as Map<String, dynamic>?;

    if (rates == null || !rates.containsKey('MMK')) {
      throw const ApiException(
        'The exchange rate response did not include MMK.',
      );
    }

    final mmkPerUsd = rates['MMK'] as num?;
    if (mmkPerUsd == null || !mmkPerUsd.isFinite || mmkPerUsd <= 0) {
      throw const ApiException(
        'The exchange rate response was missing or invalid MMK.',
      );
    }

    final source = data['source'] as String? ?? 'open.er-api.com';
    final updatedAtRaw = data['time_last_update_utc'] as String?;
    final updatedAt =
        updatedAtRaw != null
            ? DateTime.tryParse(updatedAtRaw) ?? DateTime.now()
            : DateTime.now();

    return ExchangeRate(
      mmkPerUsd: mmkPerUsd.toDouble(),
      source: source,
      updatedAt: updatedAt,
    );
  }
}

/// USD/MMK exchange rate returned from the API.
class ExchangeRate {
  const ExchangeRate({
    required this.mmkPerUsd,
    required this.source,
    required this.updatedAt,
  });

  final double mmkPerUsd;
  final String source;
  final DateTime updatedAt;

  /// Convert MMK to USD.
  double mmkToUsd(double mmk) => mmk / mmkPerUsd;

  /// Convert USD to MMK.
  double usdToMmk(double usd) => usd * mmkPerUsd;
}

/// Exception thrown when an API call fails.
class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});
  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}