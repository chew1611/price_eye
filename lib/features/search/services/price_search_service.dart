import '../../../core/services/groq_service.dart';
import '../../../core/utils/price_parser.dart';
import '../models/price_result.dart';

/// Turns Groq AI search results into [PriceResult]s.
///
/// Uses Groq's vision and language models to identify products from images
/// and estimate market prices. No external API keys required beyond GROQ_API_KEY.
class PriceSearchService {
  /// Search for products using Groq AI.
  ///
  /// Constructs the query from the identified product fields and returns
  /// a list of [PriceResult] listings.
  PriceSearchService();

  Future<List<PriceResult>> searchProduct({
    required String brand,
    required String productName,
    required String model,
    String capacity = '',
  }) async {
    // Use Groq to estimate prices based on the product details
    final priceEstimate = await GroqService.estimateProductPrices(
      brand: brand.isNotEmpty ? brand : '',
      productName: productName.isNotEmpty ? productName : '',
      model: model.isNotEmpty ? model : '',
      capacity: capacity.isNotEmpty ? capacity : '',
    );

    final retrievedAt = DateTime.now();

    final results = <PriceResult>[];
    for (final estimate in priceEstimate) {
      final title = estimate['title'] ?? '';
      final url = estimate['url'] ?? '';
      if (title.isEmpty || url.isEmpty) continue;

      final description = estimate['description'] ?? '';
      final publishedDate = estimate['publishedDate'] ?? '';

      final parsed = PriceParser.parse(title);
      results.add(
        PriceResult(
          title: title,
          url: url,
          description: description,
          publishedDate: publishedDate,
          priceText: parsed?.raw ?? '',
          amount: parsed?.amount,
          currency: parsed?.currency ?? '',
          modelMatched: estimate['modelMatched'] ?? false,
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