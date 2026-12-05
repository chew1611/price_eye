import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:testing/core/services/exchange_rate_service.dart';
import 'package:testing/features/search/models/price_result.dart';
import 'package:testing/features/search/screens/price_result_screen.dart';

void main() {
  testWidgets('sorts mixed-currency results using the exchange rate', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          exchangeRateProvider.overrideWith(
            (ref) async => ExchangeRate(
              mmkPerUsd: 4500,
              source: 'open.er-api.com',
              updatedAt: DateTime(2026, 12, 1, 6, 30),
            ),
          ),
        ],
        child: MaterialApp(
          home: PriceResultScreen(
            brand: 'Samsung',
            productName: 'Galaxy A54',
            model: 'SM-A546E',
            capacity: '128GB',
            results: [
              PriceResult(
                title: 'Galaxy A54 local shop',
                url: 'https://local.example/a54',
                description: 'Galaxy A54',
                publishedDate: '',
                priceText: '1,500,000 MMK',
                amount: 1500000,
                currency: 'MMK',
                modelMatched: true,
                retrievedAt: DateTime(2026, 12, 1),
              ),
              PriceResult(
                title: 'Galaxy A54 overseas shop',
                url: 'https://global.example/a54',
                description: 'Galaxy A54',
                publishedDate: '',
                priceText: r'$200',
                amount: 200,
                currency: 'USD',
                modelMatched: true,
                retrievedAt: DateTime(2026, 12, 1),
              ),
            ],
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    final local = tester.getTopLeft(find.text('Galaxy A54 local shop'));
    final global = tester.getTopLeft(find.text('Galaxy A54 overseas shop'));
    expect(global.dy, lessThan(local.dy));
    expect(find.text('BEST PRICE'), findsOneWidget);
    expect(find.text('1,500,000 MMK'), findsOneWidget);
    expect(find.text('900,000 MMK'), findsOneWidget);
  });

  testWidgets('shows product, shop, both prices, last checked and badge', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          exchangeRateProvider.overrideWith(
            (ref) async => ExchangeRate(
              mmkPerUsd: 4500,
              source: 'open.er-api.com',
              updatedAt: DateTime(2026, 12, 1, 6, 30),
            ),
          ),
        ],
        child: MaterialApp(
          home: PriceResultScreen(
            brand: 'Samsung',
            productName: 'Galaxy A54',
            model: 'SM-A546E',
            capacity: '128GB',
            results: [
              PriceResult(
                title: 'Galaxy A54 5G 128GB',
                url: 'https://phonemart.example/a54',
                shopName: 'PhoneMart',
                description: 'Galaxy A54 5G 128GB',
                publishedDate: '',
                priceText: '1,500,000 MMK',
                amount: 1500000,
                currency: 'MMK',
                modelMatched: true,
                retrievedAt: DateTime(2026, 12, 1, 10, 15),
              ),
              PriceResult(
                title: 'Galaxy A54 5G 128GB',
                url: 'https://shop.example/a54',
                description: 'Galaxy A54 5G 128GB',
                publishedDate: '',
                priceText: '1,800,000 MMK',
                amount: 1800000,
                currency: 'MMK',
                modelMatched: true,
                retrievedAt: DateTime(2026, 12, 1, 9, 5),
              ),
            ],
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('AI identified product'), findsOneWidget);
    expect(find.text('Samsung Galaxy A54'), findsOneWidget);
    expect(find.text('Model SM-A546E'), findsWidgets);
    expect(find.text('128GB'), findsOneWidget);

    expect(find.text('PhoneMart'), findsOneWidget);
    expect(find.text('shop.example'), findsOneWidget);

    expect(find.text('1,500,000 MMK'), findsOneWidget);
    expect(find.text('\$333.33'), findsOneWidget);
    expect(find.text('1,800,000 MMK'), findsOneWidget);
    expect(find.text('\$400.00'), findsOneWidget);

    expect(find.text('BEST PRICE'), findsOneWidget);
    expect(find.text('Last checked: 2026-12-01 10:15'), findsOneWidget);
    expect(find.text('Last checked: 2026-12-01 09:05'), findsOneWidget);
    expect(find.text('Visit shop'), findsNWidgets(2));

    await tester.drag(find.byType(ListView), const Offset(0, -500));
    await tester.pumpAndSettle();

    expect(find.textContaining('open.er-api.com'), findsOneWidget);
    expect(
      find.textContaining('Last updated: 2026-12-01 06:30'),
      findsOneWidget,
    );

    // Step 2 removed these permanently.
    expect(find.text('YOUR PURCHASE PRICE'), findsNothing);
    expect(find.text('POTENTIAL SAVING'), findsNothing);
    expect(find.textContaining('Purchase'), findsNothing);
  });
}
