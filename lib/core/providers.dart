import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:testing/core/config/api_keys.dart';
import 'package:testing/core/services/groq_service.dart';
import 'package:testing/core/services/tavily_direct_service.dart';
import 'package:testing/core/services/exchange_rate_direct_service.dart';
import 'package:testing/features/search/services/price_comparison_service.dart';
import 'package:testing/features/search/services/price_search_service.dart';
import 'package:testing/features/search/models/price_result.dart';

// API keys configured at build time (or fallback constants).
final apiKeysProvider = Provider<Map<String, String>>((ref) {
  return {
    'groqKey': ApiKeys.groqKey,
    'tavilyKey': ApiKeys.tavilyKey,
  };
});

// Product identifier using Groq Vision directly (no server required).
final groqServiceProvider = Provider<GroqService>((ref) => GroqService());

/// Tavily search service used by the price search service.
final tavilyDirectServiceProvider = Provider<TavilyDirectService>((ref) =>
    TavilyDirectService());

/// Search for products using Tavily.
///
/// Constructs the query from the identified product fields and returns
/// a list of [PriceResult] listings.
final priceSearchServiceProvider = Provider<PriceSearchService>((ref) {
  return PriceSearchService(tavily: ref.watch(tavilyDirectServiceProvider));
});

// Verify and sort search results based on product match.
final priceComparisonServiceProvider =
    Provider<PriceComparisonService>((ref) => PriceComparisonService());

/// Exchange rate fetched once and cached.
final exchangeRateProvider = FutureProvider<ExchangeRate>((ref) async {
  return await ExchangeRateDirectService.fetch();
});