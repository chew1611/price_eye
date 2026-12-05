import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:testing/main.dart';

void main() {
  testWidgets('shows the PriceEye home screen', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: PriceEyeApp()),
    );

    expect(find.text('PriceEye'), findsOneWidget);
    expect(find.text('Snap it. Know the price.'), findsOneWidget);
    expect(find.text('Take a photo'), findsOneWidget);
    expect(find.text('Choose from gallery'), findsOneWidget);
  });
}
