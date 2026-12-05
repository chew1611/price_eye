import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:testing/core/services/api_client.dart';
import 'package:testing/core/services/gemini_service.dart';

void main() {
  test(
    'sends an image to the Worker and returns product recognition',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'priceeye-image-',
      );
      final image = File('${directory.path}/product.png');
      await image.writeAsBytes([1, 2, 3]);

      final client = MockClient((request) async {
        expect(request.method, 'POST');
        expect(request.url.toString(), 'https://api.test/identify');
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body['imageBase64'], base64Encode([1, 2, 3]));
        expect(body['mimeType'], 'image/png');
        expect(body['userMessage'], 'Which model is this?');

        return http.Response(
          jsonEncode({'brand': 'Samsung', 'product_name': 'Galaxy A54'}),
          200,
        );
      });

      final service = GeminiService(
        api: ApiClient(baseUrl: 'https://api.test', client: client),
      );
      final product = await service.identifyProduct(
        imagePath: image.path,
        userMessage: 'Which model is this?',
      );

      expect(product['brand'], 'Samsung');
      expect(product['product_name'], 'Galaxy A54');

      await directory.delete(recursive: true);
    },
  );
}
