import 'package:flutter_test/flutter_test.dart';

import 'package:testing/core/services/groq_service.dart';
import 'package:testing/features/search/services/price_search_service.dart';

void main() {
  test(
    'PriceSearchService and GroqService can be instantiated',
    () async {
      // Test with fallback key (no actual API call needed for unit test)
      final service = PriceSearchService();

      // Test that the service is created correctly
      expect(service, isNotNull);

      // Verify GroqService is properly initialized
      final groq = GroqService();
      expect(groq, isNotNull);
    },
  );
}