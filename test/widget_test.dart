import 'package:caisse_restaurant/screens/orders_list_screen.dart';
import 'package:caisse_restaurant/test/firebase_mock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:caisse_restaurant/main.dart';

void main() {
  // Setup Firebase mock for testing
  // setupFirebaseMocks();

  testWidgets('App launches correctly', (WidgetTester tester) async {
    // Build our app and trigger a frame
    await tester.pumpWidget(const MyApp());

    // Verify the app launches with the OrdersListScreen
    expect(find.byType(OrdersListScreen), findsOneWidget);

    // Verify there's no counter text (removed from original test)
    expect(find.text('0'), findsNothing);
    expect(find.text('1'), findsNothing);
  });
}