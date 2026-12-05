import 'package:flutter_test/flutter_test.dart';

import 'package:testing/features/search/models/price_result.dart';
import 'package:testing/features/search/services/price_comparison_service.dart';

PriceResult _result(
  String title, {
  String description = '',
  String url = 'https://example.com/item',
  double? amount = 1000000,
  String currency = 'MMK',
}) {
  return PriceResult(
    title: title,
    url: url,
    description: description,
    publishedDate: '',
    priceText: amount == null ? '' : '$amount $currency',
    amount: amount,
    currency: currency,
    modelMatched: false,
    retrievedAt: DateTime(2026, 12, 1),
  );
}

void main() {
  final service = PriceComparisonService();

  group('verifyAndSort', () {
    test('keeps an exact model match', () {
      final results = service.verifyAndSort(
        results: [
          _result(
            'Samsung Galaxy A54 5G SM-A546E 128GB',
            url: 'https://shop.example/a54',
          ),
        ],
        brand: 'Samsung',
        productName: 'Galaxy A54',
        model: 'SM-A546E',
      );

      expect(results, hasLength(1));
      expect(results.first.modelMatched, isTrue);
    });

    test('rejects a different model number', () {
      final results = service.verifyAndSort(
        results: [
          _result(
            'Samsung Galaxy A53 5G SM-A536E 128GB',
            url: 'https://shop.example/a53',
          ),
        ],
        brand: 'Samsung',
        productName: 'Galaxy A54',
        model: 'SM-A546E',
      );

      expect(results, isEmpty);
    });

    test('does not match model numbers embedded in longer identifiers', () {
      final results = service.verifyAndSort(
        results: [
          _result(
            'Samsung Galaxy A54 SM-A546EX 128GB',
            url: 'https://shop.example/a546ex',
          ),
        ],
        brand: 'Samsung',
        productName: 'Galaxy A54',
        model: 'SM-A546E',
      );

      expect(results, isEmpty);
    });

    test('rejects same brand but different model in name fallback', () {
      final results = service.verifyAndSort(
        results: [
          _result('Xiaomi Redmi Note 13 5G 128GB', url: 'https://a.com/13'),
          _result('Xiaomi Redmi Note 12 128GB', url: 'https://a.com/12'),
        ],
        brand: 'Xiaomi',
        productName: 'Redmi Note 13',
        model: '',
      );

      expect(results, hasLength(1));
      expect(results.first.title, contains('Note 13'));
    });

    test('rejects a listing for a different brand', () {
      final results = service.verifyAndSort(
        results: [
          _result('Apple iPhone 15 128GB', url: 'https://a.com/iphone'),
        ],
        brand: 'Samsung',
        productName: 'Galaxy A54',
        model: '',
      );

      expect(results, isEmpty);
    });

    test('rejects incompatible stated capacity', () {
      final results = service.verifyAndSort(
        results: [
          _result(
            'Samsung Galaxy A54 SM-A546E 256GB',
            url: 'https://a.com/256',
          ),
        ],
        brand: 'Samsung',
        productName: 'Galaxy A54',
        model: 'SM-A546E',
        capacity: '128GB',
      );

      expect(results, isEmpty);
    });

    test('keeps listing when capacity is unstated', () {
      final results = service.verifyAndSort(
        results: [
          _result('Samsung Galaxy A54 SM-A546E', url: 'https://a.com/unstated'),
        ],
        brand: 'Samsung',
        productName: 'Galaxy A54',
        model: 'SM-A546E',
        capacity: '128GB',
      );

      expect(results, hasLength(1));
    });

    test('drops listings without a stated price', () {
      final results = service.verifyAndSort(
        results: [
          _result(
            'Samsung Galaxy A54 SM-A546E',
            url: 'https://a.com/noprice',
            amount: null,
          ),
        ],
        brand: 'Samsung',
        productName: 'Galaxy A54',
        model: 'SM-A546E',
      );

      expect(results, isEmpty);
    });

    test('drops accessories that mention the model', () {
      final results = service.verifyAndSort(
        results: [
          _result(
            'Samsung Galaxy A54 SM-A546E Case Cover',
            url: 'https://a.com/case',
          ),
          _result(
            'For Samsung Galaxy A54 Screen Protector',
            url: 'https://a.com/protector',
          ),
        ],
        brand: 'Samsung',
        productName: 'Galaxy A54',
        model: 'SM-A546E',
      );

      expect(results, isEmpty);
    });

    test('drops advertisements and comparison pages', () {
      final results = service.verifyAndSort(
        results: [
          _result(
            'Sponsored: Samsung Galaxy A54 SM-A546E',
            url: 'https://a.com/sponsored',
          ),
          _result(
            'Samsung Galaxy A54 SM-A546E',
            url: 'https://googleadservices.com/pagead/aclk?x=1',
          ),
          _result(
            'Top 10 Best Samsung Galaxy A54 Deals',
            url: 'https://a.com/listicle',
          ),
          _result('Samsung Galaxy A54 vs Galaxy A53', url: 'https://a.com/vs'),
        ],
        brand: 'Samsung',
        productName: 'Galaxy A54',
        model: 'SM-A546E',
      );

      expect(results, isEmpty);
    });

    test('dedupes by URL ignoring tracking params', () {
      final results = service.verifyAndSort(
        results: [
          _result(
            'Samsung Galaxy A54 SM-A546E 128GB',
            url: 'https://shop.example/a54?utm_source=google&ref=1',
            amount: 1600000,
          ),
          _result(
            'Samsung Galaxy A54 SM-A546E 128GB',
            url: 'https://shop.example/a54?utm_source=bing',
            amount: 1500000,
          ),
        ],
        brand: 'Samsung',
        productName: 'Galaxy A54',
        model: 'SM-A546E',
      );

      expect(results, hasLength(1));
      expect(results.first.amount, 1500000);
      expect(results.first.url, 'https://shop.example/a54?utm_source=bing');
    });

    test('dedupes without comparing raw MMK and USD amounts', () {
      final results = service.verifyAndSort(
        results: [
          _result(
            'Samsung Galaxy A54 SM-A546E 128GB',
            url: 'https://shop.example/a54',
            amount: 1500000,
          ),
          _result(
            'Samsung Galaxy A54 SM-A546E 128GB',
            url: 'https://shop.example/a54',
            amount: 300,
            currency: 'USD',
          ),
        ],
        brand: 'Samsung',
        productName: 'Galaxy A54',
        model: 'SM-A546E',
      );

      expect(results, hasLength(1));
      expect(results.first.currency, 'MMK');
      expect(results.first.amount, 1500000);
    });

    test('dedupes by host and normalized title', () {
      final results = service.verifyAndSort(
        results: [
          _result(
            'Samsung Galaxy A54 SM-A546E 128GB',
            url: 'https://shop.example/p/1',
            amount: 1700000,
          ),
          _result(
            'Samsung  Galaxy   A54 SM-A546E 128GB',
            url: 'https://shop.example/p/2',
            amount: 1600000,
          ),
        ],
        brand: 'Samsung',
        productName: 'Galaxy A54',
        model: 'SM-A546E',
      );

      expect(results, hasLength(1));
      expect(results.first.amount, 1600000);
    });

    test('sorts cheapest first', () {
      final results = service.verifyAndSort(
        results: [
          _result(
            'Samsung Galaxy A54 SM-A546E 128GB',
            url: 'https://a.com/1',
            amount: 2000000,
          ),
          _result(
            'Samsung Galaxy A54 SM-A546E 128GB',
            url: 'https://b.com/2',
            amount: 1500000,
          ),
        ],
        brand: 'Samsung',
        productName: 'Galaxy A54',
        model: 'SM-A546E',
      );

      expect(results.map((r) => r.amount), [1500000, 2000000]);
    });
  });
}
