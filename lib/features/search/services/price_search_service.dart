import '../../../core/services/tavily_direct_service.dart';
import '../../../core/utils/price_parser.dart';
import '../models/price_result.dart';

/// Turns Tavily search snippets into [PriceResult]s.
///
/// This layer deliberately keeps listings without a price: verification and
/// filtering happen in [PriceComparisonService], and the result screen must
/// remain useful even when only some listings state a price.
class PriceSearchService {
  PriceSearchService({required TavilyDirectService tavily}) : _tavily = tavily;

  final TavilyDirectService _tavily;

  Future<List<PriceResult>> searchProduct({
    required String brand,
    required String productName,
    required String model,
    String capacity = '',
  }) async {
    final query = [
      brand,
      productName,
      model,
      capacity,
      'Myanmar',
      'price',
      'MMK',
      'shop',
    ].where((part) => part.trim().isNotEmpty).join(' ').replaceAll(
      RegExp(r'\s+'),
      ' ',
    );

    final rawResults = await _tavily.search(query: query);
    final retrievedAt = DateTime.now();

    final results = <PriceResult>[];
    for (final raw in rawResults) {
      final title = (raw['title'] ?? '').toString().trim();
      final url = (raw['url'] ?? '').toString().trim();
      if (title.isEmpty || url.isEmpty) continue;

      final description = (raw['content'] ?? raw['description'] ?? '')
          .toString()
          .trim();
      final publishedDate =
          (raw['published_date'] ?? raw['publishedDate'] ?? '')
              .toString()
              .trim();

      final parsed = PriceParser.parse('$title\n$description');
      results.add(
        PriceResult(
          title: title,
          url: url,
          description: description,
          publishedDate: publishedDate,
          priceText: parsed?.raw ?? '',
          amount: parsed?.amount,
          currency: parsed?.currency ?? '',
          modelMatched: false,
          retrievedAt: retrievedAt,
          shopName: _shopNameFromUrl(url),
        ),
      );
    }

    return results;
  }

  static String _shopNameFromUrl(String url) {
    final host = Uri.tryParse(url)?.host ?? '';
    if (host.startsWith('www.')) return host.substring(4);
    return host;
  }
}