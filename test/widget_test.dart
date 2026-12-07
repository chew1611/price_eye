import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:testing/main.dart';

void main() {
  testWidgets('shows the PriceEye scanner home screen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(child: PriceEyeApp()),
    );

    expect(
      find.text('Scan any product,\nfind the best price instantly'),
      findsOneWidget,
    );
    expect(find.text('Take Photo'), findsOneWidget);
    expect(find.text('Upload Image'), findsOneWidget);
    expect(find.text('Try a Sample Scan'), findsOneWidget);
    expect(find.text('Or paste product name...'), findsOneWidget);
  });
}
