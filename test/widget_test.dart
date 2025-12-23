// Widget test for Merchant App

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:merchant_app/main.dart';

void main() {
  testWidgets('App renders without error', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const ProviderScope(child: MerchantApp()));

    // Verify that the app renders
    expect(find.text('Dashboard'), findsOneWidget);
  });
}
