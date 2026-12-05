import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'config/app_config.dart';
import 'services/api_client.dart';
import 'services/gemini_service.dart';
import 'services/tavily_service.dart';
import '../features/search/services/price_comparison_service.dart';
import '../features/search/services/price_search_service.dart';

/// The single HTTP client used by the feature services.
final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient(baseUrl: AppConfig.apiBaseUrl);
});

final geminiServiceProvider = Provider<GeminiService>((ref) {
  return GeminiService(api: ref.watch(apiClientProvider));
});

final tavilyServiceProvider = Provider<TavilyService>((ref) {
  return TavilyService(api: ref.watch(apiClientProvider));
});

final priceSearchServiceProvider = Provider<PriceSearchService>((ref) {
  return PriceSearchService(tavily: ref.watch(tavilyServiceProvider));
});

final priceComparisonServiceProvider = Provider<PriceComparisonService>((ref) {
  return PriceComparisonService();
});
