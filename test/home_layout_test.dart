import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:testing/main.dart';

void main() {
  testWidgets('background fills the screen and input clears the keyboard', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    tester.view.padding = const FakeViewPadding(top: 24, bottom: 34);
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const ProviderScope(child: PriceEyeApp()));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);

    // The gradient base itself must cover the whole screen, including the
    // status-bar and navigation-bar insets.
    final gradientBox = tester
        .widgetList<DecoratedBox>(find.byType(DecoratedBox))
        .firstWhere((box) {
          final decoration = box.decoration;
          return decoration is BoxDecoration &&
              decoration.gradient is LinearGradient &&
              (decoration.gradient! as LinearGradient).colors.first ==
                  const Color(0xFFF7F3FF);
        });
    expect(
      tester.getRect(find.byWidget(gradientBox)),
      const Rect.fromLTWH(0, 0, 360, 640),
    );

    // With the keyboard open the input bar must sit above it.
    final fieldRect = tester.getRect(find.byType(TextField));
    expect(fieldRect.bottom, lessThanOrEqualTo(640 - 300));
    expect(tester.takeException(), isNull);
  });

  testWidgets('sending text switches to chat with a result card', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const ProviderScope(child: PriceEyeApp()));

    await tester.enterText(find.byType(TextField), 'Sony headphones');
    await tester.pump();

    await tester.tap(find.byIcon(Icons.arrow_upward_rounded));
    await tester.pump();

    // Let the welcome -> chat transition finish before checking the swap.
    await tester.pump(const Duration(milliseconds: 400));

    // Chat mode: app bar with a clear/"New Scan" action replaces the welcome.
    expect(find.text('New Scan'), findsOneWidget);
    expect(find.text('Take Photo'), findsNothing);

    // Let the simulated assistant reply arrive.
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();

    expect(find.text('Sony headphones'), findsWidgets);
    expect(find.text('✨ Best Deal Found'), findsOneWidget);
    expect(find.text('Shop.com.mm'), findsOneWidget);
    expect(find.text('1,850,000 MMK'), findsOneWidget);
    expect(find.text('🚚 Free delivery?'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // "New Scan" returns to the welcome view.
    await tester.tap(find.text('New Scan'));
    await tester.pumpAndSettle();
    expect(find.text('Take Photo'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
