import 'api_client.dart';

/// Calls the Worker's `/search` route, which proxies Tavily.
class TavilyService {
  TavilyService({ApiClient? api}) : _api = api;

  final ApiClient? _api;

  Future<List<Map<String, dynamic>>> search({required String query}) async {
    final api = _api;
    if (api == null) {
      throw const ApiException('The search service is not configured.');
    }

    final data = await api.postJson('/search', {'query': query});
    final results = data['results'];
    if (results is! List) {
      throw const ApiException(
        'The PriceEye search response was missing results.',
      );
    }

    return results
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList(growable: false);
  }
}
