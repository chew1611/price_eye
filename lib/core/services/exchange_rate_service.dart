import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/app_config.dart';
import 'api_client.dart';

/// USD/MMK exchange rate returned by the Worker.
class ExchangeRate {
  const ExchangeRate({
    required this.mmkPerUsd,
    required this.source,
    required this.updatedAt,
  });

  final double mmkPerUsd;
  final String source;
  final DateTime updatedAt;

  double mmkToUsd(num mmk) => mmk / mmkPerUsd;

  double usdToMmk(num usd) => usd * mmkPerUsd;
}

/// Fetches the rate from `GET /rate` and caches it for an hour.
///
/// If the rate cannot be fetched the UI keeps showing each listing's original
/// currency; it never guesses a conversion.
class ExchangeRateService {
  ExchangeRateService({required ApiClient api, DateTime Function()? now})
    : _api = api,
      _now = now ?? DateTime.now;

  static const Duration cacheDuration = Duration(hours: 1);

  final ApiClient _api;
  final DateTime Function() _now;

  ExchangeRate? _cached;
  DateTime? _cachedAt;

  Future<ExchangeRate> fetch({bool forceRefresh = false}) async {
    final now = _now();
    final cached = _cached;
    final cachedAt = _cachedAt;

    if (!forceRefresh &&
        cached != null &&
        cachedAt != null &&
        now.difference(cachedAt) < cacheDuration) {
      return cached;
    }

    final data = await _api.getJson('/rate');
    final rawRate = data['rate'];
    final rate = rawRate is num ? rawRate.toDouble() : null;
    if (rate == null || !rate.isFinite || rate <= 0) {
      throw const ApiException(
        'The exchange rate response did not include a valid rate.',
      );
    }

    final source = (data['source'] as String?)?.trim();
    final updatedAt = DateTime.tryParse('${data['updatedAt'] ?? ''}') ?? now;

    final exchangeRate = ExchangeRate(
      mmkPerUsd: rate,
      source: source == null || source.isEmpty ? 'open.er-api.com' : source,
      updatedAt: updatedAt,
    );

    _cached = exchangeRate;
    _cachedAt = now;
    return exchangeRate;
  }
}

/// Shared rate used by the result screen.
final exchangeRateProvider = FutureProvider<ExchangeRate>((ref) {
  return ExchangeRateService(
    api: ApiClient(baseUrl: AppConfig.apiBaseUrl),
  ).fetch();
});
