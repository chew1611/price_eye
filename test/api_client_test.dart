import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:testing/core/services/api_client.dart';

void main() {
  test('posts JSON and decodes the response', () async {
    final client = MockClient((request) async {
      expect(request.method, 'POST');
      expect(request.url.toString(), 'http://api.test/search');

      final body = jsonDecode(request.body) as Map<String, dynamic>;
      expect(body['query'], 'iphone 15');

      return http.Response(jsonEncode({'results': []}), 200);
    });

    final api = ApiClient(baseUrl: 'http://api.test', client: client);
    final data = await api.postJson('/search', {'query': 'iphone 15'});

    expect(data['results'], isEmpty);
  });

  test('strips a trailing slash from the base url', () async {
    final client = MockClient((request) async {
      expect(request.url.toString(), 'http://api.test/rate');
      return http.Response(jsonEncode({'rate': 4500}), 200);
    });

    final api = ApiClient(baseUrl: 'http://api.test/', client: client);

    expect((await api.getJson('/rate'))['rate'], 4500);
  });

  test('surfaces the server error message', () async {
    final client = MockClient(
      (_) async => http.Response(
        jsonEncode({'error': 'TAVILY_API_KEY is not configured.'}),
        500,
      ),
    );

    final api = ApiClient(baseUrl: 'http://api.test', client: client);

    expect(
      () => api.postJson('/search', {'query': 'x'}),
      throwsA(
        isA<ApiException>()
            .having(
              (error) => error.message,
              'message',
              'TAVILY_API_KEY is not configured.',
            )
            .having((error) => error.statusCode, 'statusCode', 500),
      ),
    );
  });

  test('surfaces rate limit/quota errors', () async {
    final client = MockClient(
      (_) async => http.Response(
        jsonEncode({'error': 'Quota exceeded. Please try again later.'}),
        429,
      ),
    );

    final api = ApiClient(baseUrl: 'http://api.test', client: client);

    expect(
      () => api.postJson('/search', {'query': 'x'}),
      throwsA(
        isA<ApiException>()
            .having((error) => error.statusCode, 'statusCode', 429)
            .having((error) => error.isRateLimit, 'isRateLimit', true)
            .having(
              (error) => error.message,
              'message',
              'Quota exceeded. Please try again later.',
            ),
      ),
    );
  });

  test('rejects a non-object response body', () async {
    final client = MockClient(
      (_) async => http.Response(jsonEncode(['unexpected']), 200),
    );

    final api = ApiClient(baseUrl: 'http://api.test', client: client);

    expect(() => api.getJson('/rate'), throwsA(isA<ApiException>()));
  });

  test('reports invalid JSON as an API response error', () async {
    final client = MockClient(
      (_) async => http.Response('<html>error</html>', 200),
    );
    final api = ApiClient(baseUrl: 'http://api.test', client: client);

    expect(
      () => api.getJson('/rate'),
      throwsA(
        isA<ApiException>().having(
          (error) => error.message,
          'message',
          'The PriceEye server returned an invalid response.',
        ),
      ),
    );
  });

  test('uses a helpful message when the server omits its error body', () async {
    final client = MockClient((_) async => http.Response('', 404));
    final api = ApiClient(baseUrl: 'http://api.test', client: client);

    expect(
      () => api.getJson('/missing'),
      throwsA(
        isA<ApiException>().having(
          (error) => error.message,
          'message',
          'The requested PriceEye service was not found. Check the Worker URL.',
        ),
      ),
    );
  });
}
