// ignore_for_file: deprecated_member_use
// Basic widget tests for the onboarding flow.

import 'package:flutter_test/flutter_test.dart';

import 'package:mobile/main.dart';

void main() {
  testWidgets('Onboarding screen renders first page', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    // The headline is rendered twice: once in the hero, once in the text block.
    expect(find.text('Welcome to\nTumNenh'), findsWidgets);
    expect(find.text('Get Started'), findsOneWidget);
  });

  testWidgets('Tapping the button advances to the next page',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    expect(find.text('Roles'), findsWidgets);
    expect(find.text('Next'), findsOneWidget);
  });

  testWidgets('Third page shows the Fast Delivery headline',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    expect(find.text('Fast Delivery'), findsWidgets);
    expect(find.text('Start Exploring'), findsOneWidget);
  });
}
