import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:testing/core/services/api_client.dart';
import 'exchange_rate_direct_service.dart';

// USD/MMK exchange rate returned from the direct API.
// Defined in exchange_rate_direct_service.dart and re-exported here for convenience.
export 'exchange_rate_direct_service.dart' show ExchangeRate;

/// Fetches the rate from open.er-api.com.
///
/// If the rate cannot be fetched the UI keeps showing each listing's original
/// currency; it never guesses a conversion.
class ExchangeRateService {
  ExchangeRateService({this.api});

  final ApiClient? api;

  static const Duration cacheDuration = Duration(hours: 1);

  Future<ExchangeRate> fetch({bool forceRefresh = false}) =>
      ExchangeRateDirectService.fetch();
}

/// Shared rate used by the result screen.
final exchangeRateProvider = FutureProvider<ExchangeRate>((ref) {
  return ExchangeRateService().fetch();
});
