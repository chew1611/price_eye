import 'package:flutter_test/flutter_test.dart';

import 'package:testing/core/services/tavily_direct_service.dart';
import 'package:testing/core/utils/price_parser.dart';
import 'package:testing/features/search/services/price_search_service.dart';

class _FakeTavilyService extends TavilyDirectService {
  _FakeTavilyService(this._results);

  final List<Map<String, dynamic>> _results;
  String? lastQuery;

  @override
  Future<List<Map<String, dynamic>>> search({required String query}) async {
    lastQuery = query;
    return _results;
  }
}

void main() {
  test(
    'builds a specific query and preserves source URL with parsed price',
    () async {
      final fake = _FakeTavilyService([
        {
          'title': 'Samsung Galaxy A54 5G (SM-A546E) 128GB',
          'url': 'https://shop.example/a54?utm_source=test',
          'content': 'Now 1,500,000 MMK only',
          'published_date': '2026-12-01',
        },
        {
          'title': 'Samsung Galaxy A54 guide',
          'url': 'https://blog.example/a54',
          'content': 'Specs and release date, no price listed.',
          'published_date': '2026-11-20',
        },
      ]);

      final service = PriceSearchService(tavily: fake);
      final results = await service.searchProduct(
        brand: 'Samsung',
        productName: 'Galaxy A54',
        model: 'SM-A546E',
      );

      expect(
        fake.lastQuery,
        'Samsung Galaxy A54 SM-A546E Myanmar price MMK shop',
      );
      expect(results, hasLength(2));

      final priced = results.first;
      expect(priced.url, 'https://shop.example/a54?utm_source=test');
      expect(priced.shopName, 'shop.example');
      expect(priced.hasPrice, isTrue);
      expect(priced.amount, 1500000);
      expect(priced.currency, PriceParser.mmk);

      final unpriced = results.last;
      expect(unpriced.url, 'https://blog.example/a54');
      expect(unpriced.shopName, 'blog.example');
      expect(unpriced.hasPrice, isFalse);
    },
  );
}
