// Widget tests for the TumNenh auth flow (Section 2).
//
// These replace the default counter smoke test that shipped with
// `flutter create` — that test tapped a "+" button that no longer exists and
// failed as soon as main.dart switched to the sign-in screen.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mobile/main.dart';

void main() {
  testWidgets('sign-in screen renders the auth form',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.text('Sign in'), findsOneWidget);
    expect(find.text('Continue'), findsOneWidget);
    expect(find.text('Create an Account'), findsOneWidget);
    expect(find.text('Forgot Password?'), findsOneWidget);

    // E-mail + password.
    expect(find.byType(TextField), findsNWidgets(2));
  });

  testWidgets('sign-in screen sits on a white background',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    final Scaffold scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
    expect(scaffold.backgroundColor, const Color(0xFFFFFFFF));
  });

  testWidgets('submitting an empty form shows a validation message',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Continue'));
    await tester.pump();

    expect(find.text('Please enter both email and password'), findsOneWidget);
  });

  testWidgets('create an account opens the sign-up screen',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    final Finder createAccount = find.text('Create an Account');
    await tester.ensureVisible(createAccount);
    await tester.tap(createAccount);
    await tester.pumpAndSettle();

    expect(find.text('Sign Up'), findsOneWidget);
    // First name, last name, e-mail, password.
    expect(find.byType(TextField), findsNWidgets(4));
  });
}
