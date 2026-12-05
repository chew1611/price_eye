import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:testing/core/services/api_client.dart';
import 'package:testing/core/services/exchange_rate_service.dart';

void main() {
  test('parses the rate payload and converts both ways', () async {
    final client = MockClient(
      (_) async => http.Response(
        jsonEncode({
          'base': 'USD',
          'quote': 'MMK',
          'rate': 4500.0,
          'source': 'open.er-api.com',
          'updatedAt': '2026-12-01T00:02:31.000Z',
        }),
        200,
      ),
    );

    final service = ExchangeRateService(
      api: ApiClient(baseUrl: 'http://api.test', client: client),
    );

    final rate = await service.fetch();

    expect(rate.mmkPerUsd, 4500);
    expect(rate.source, 'open.er-api.com');
    expect(rate.updatedAt.toUtc(), DateTime.utc(2026, 12, 1, 0, 2, 31));

    expect(rate.mmkToUsd(9000), 2);
    expect(rate.usdToMmk(2), 9000);
  });

  test('reuses the cached rate for one hour', () async {
    var calls = 0;

    final client = MockClient((_) async {
      calls++;
      return http.Response(
        jsonEncode({
          'rate': 4500,
          'source': 'open.er-api.com',
          'updatedAt': '2026-12-01T00:02:31.000Z',
        }),
        200,
      );
    });

    final service = ExchangeRateService(
      api: ApiClient(baseUrl: 'http://api.test', client: client),
    );

    await service.fetch();
    await service.fetch();

    expect(calls, 1);
  });

  test('rejects a missing rate', () async {
    final client = MockClient(
      (_) async => http.Response(jsonEncode({'source': 'x'}), 200),
    );

    final service = ExchangeRateService(
      api: ApiClient(baseUrl: 'http://api.test', client: client),
    );

    expect(() => service.fetch(), throwsA(isA<ApiException>()));
  });
}
