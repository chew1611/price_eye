import 'package:flutter_test/flutter_test.dart';

import 'package:testing/core/utils/price_parser.dart';

void main() {
  group('PriceParser', () {
    test('ignores bare numbers that are not prices', () {
      expect(PriceParser.parse('Apple iPhone 15 Pro Max 256GB'), isNull);
      expect(
        PriceParser.parse('Galaxy S24 5G 12GB RAM 6.7 inch 120Hz'),
        isNull,
      );
    });

    test('reads MMK stated after the amount', () {
      final price = PriceParser.parse('Samsung Galaxy S24 - 2,450,000 MMK');

      expect(price, isNotNull);
      expect(price!.amount, 2450000);
      expect(price.currency, PriceParser.mmk);
    });

    test('reads MMK stated before the amount', () {
      final price = PriceParser.parse('Price: Ks 1,850,000 only');

      expect(price!.amount, 1850000);
      expect(price.currency, PriceParser.mmk);
    });

    test('reads the Myanmar kyat marker', () {
      final price = PriceParser.parse('ဈေးနှုန်း 120000 ကျပ်');

      expect(price!.amount, 120000);
      expect(price.currency, PriceParser.mmk);
    });

    test('reads USD with a symbol prefix', () {
      final price = PriceParser.parse('Sony WH-1000XM5 \$348.00');

      expect(price!.amount, 348);
      expect(price.currency, PriceParser.usd);
    });

    test('reads USD stated after the amount', () {
      final price = PriceParser.parse('Sony WH-1000XM5 348 USD');

      expect(price!.amount, 348);
      expect(price.currency, PriceParser.usd);
    });

    test('keeps decimals on MMK amounts', () {
      final price = PriceParser.parse('45,999.50 MMK');

      expect(price!.amount, 45999.5);
    });

    test('ignores implausibly small amounts', () {
      expect(PriceParser.parse('Only 10 MMK deposit today'), isNull);
    });

    test('ignores financing instalments', () {
      expect(PriceParser.parse('iPhone 15 Pro \$199/mo x 12'), isNull);
      expect(PriceParser.parse('1,299 USD per month'), isNull);
    });

    test('keeps a per-piece unit price', () {
      final price = PriceParser.parse('2,000,000 MMK x 2 items');

      expect(price!.amount, 2000000);
    });

    test('prefers the MMK price when both currencies appear', () {
      final price = PriceParser.parse('1,200,000 MMK (approx \$570)');

      expect(price!.currency, PriceParser.mmk);
      expect(price.amount, 1200000);
    });

    test('keeps the raw matched text', () {
      final price = PriceParser.parse('Now 2,450,000 MMK only');

      expect(price!.raw, '2,450,000 MMK');
    });

    test('parseAll skips prices in rejected contexts by default', () {
      final prices = PriceParser.parseAll(
        'Was 2,000,000 MMK, now 1,800,000 MMK',
      );

      expect(prices.map((p) => p.amount), [1800000]);
    });

    test('ignores discount, deposit, shipping and threshold amounts', () {
      expect(PriceParser.parse('Save 50,000 MMK today'), isNull);
      expect(PriceParser.parse('10,000 MMK off'), isNull);
      expect(PriceParser.parse('Deposit 100,000 MMK required'), isNull);
      expect(PriceParser.parse('Shipping fee 5,000 MMK'), isNull);
      expect(PriceParser.parse('Free shipping over 50,000 MMK'), isNull);
      expect(PriceParser.parse('Delivery above \$50'), isNull);
    });

    test('reads common USD formats', () {
      expect(PriceParser.parse(r'Price: $1,299.99')!.amount, 1299.99);
      expect(PriceParser.parse('Price: USD 1299')!.amount, 1299);
      expect(PriceParser.parse('Price: 1299 USD')!.amount, 1299);
      expect(PriceParser.parse(r'US$ 1,299.00')!.amount, 1299);
    });
  });
}
