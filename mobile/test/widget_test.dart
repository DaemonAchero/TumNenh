// Widget tests for the TumNenh auth flow (Section 2).
//
// The mock-up is a 430 x 932 frame, so every test runs on a phone-sized
// viewport and loads the bundled Inter fonts for realistic text metrics.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mobile/main.dart';
import 'package:mobile/section_2/auth_pages.dart';
import 'package:mobile/section_2/auth_theme.dart';
import 'package:mobile/section_2/sign_up_screen.dart';

import 'helpers/font_loader.dart';

Future<void> _pumpAuthApp(
  WidgetTester tester, {
  Size size = const Size(430, 932),
  Widget? home,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    home == null ? const MyApp() : MaterialApp(home: home),
  );
  await tester.pumpAndSettle();
}

double _currentPage(WidgetTester tester) {
  final PageView view = tester.widget<PageView>(
    find.byKey(const ValueKey<String>('auth-page-view')),
  );
  return view.controller!.page!;
}

Finder _inSignIn(Finder matching) =>
    find.descendant(of: find.byType(SignInPage), matching: matching);

Finder _inSignUp(Finder matching) =>
    find.descendant(of: find.byType(SignUpPage), matching: matching);

Future<void> _openSignUp(WidgetTester tester) async {
  await tester.tap(_inSignIn(find.text('Create an Account')));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadInterFonts();
  });

  group('Sign In screen', () {
    testWidgets('renders the mock-up content', (tester) async {
      await _pumpAuthApp(tester);

      expect(_inSignIn(find.text('Sign in')), findsOneWidget);
      expect(
        _inSignIn(
          find.text(
            'To sign in to the application, enter\nyour email and password',
          ),
        ),
        findsOneWidget,
      );
      expect(_inSignIn(find.text('E-mail')), findsOneWidget);
      expect(_inSignIn(find.text('Password')), findsOneWidget);
      expect(_inSignIn(find.text('Forgot Password?')), findsOneWidget);
      expect(_inSignIn(find.text('Continue')), findsOneWidget);
      expect(_inSignIn(find.text('Don’t have account?')), findsOneWidget);
      expect(_inSignIn(find.text('Create an Account')), findsOneWidget);
      expect(_inSignIn(find.byType(TextField)), findsNWidgets(2));

      // Legal footer with both underlined links.
      expect(find.textContaining('I have read and agree'), findsOneWidget);
      expect(find.textContaining('Term Sheet,'), findsOneWidget);
      expect(find.textContaining('Privacy Policy'), findsOneWidget);
    });

    testWidgets('uses the grey canvas and white rounded card', (tester) async {
      await _pumpAuthApp(tester);

      final Scaffold scaffold = tester.widget<Scaffold>(
        find.byType(Scaffold).first,
      );
      expect(scaffold.backgroundColor, AuthTheme.canvas);

      final ClipRRect card = tester.widget<ClipRRect>(
        find.byKey(const ValueKey<String>('auth-card')),
      );
      expect(card.borderRadius, BorderRadius.circular(AuthTheme.cardRadius));

      // Both auth mock-ups highlight the third step of the slide indicator.
      final AuthPageIndicator indicator = tester.widget<AuthPageIndicator>(
        _inSignIn(find.byType(AuthPageIndicator)),
      );
      expect(indicator.activeIndex, 2);
      expect(indicator.steps, 3);
    });

    testWidgets('empty submit shows a validation message', (tester) async {
      await _pumpAuthApp(tester);

      await tester.tap(_inSignIn(find.text('Continue')));
      await tester.pump();

      expect(find.text('Please enter both email and password'), findsOneWidget);
    });

    testWidgets('filled submit acknowledges the e-mail', (tester) async {
      await _pumpAuthApp(tester);

      await tester.enterText(
        _inSignIn(find.byType(TextField)).at(0),
        'mey@tumnenh.app',
      );
      await tester.enterText(
        _inSignIn(find.byType(TextField)).at(1),
        'secret123',
      );
      await tester.tap(_inSignIn(find.text('Continue')));
      await tester.pump();

      expect(find.text('Signing in as mey@tumnenh.app...'), findsOneWidget);
    });
  });

  group('Sliding Sign In / Sign Up tab', () {
    testWidgets('Create an Account slides to Sign Up and Sign In slides back', (
      tester,
    ) async {
      await _pumpAuthApp(tester);
      expect(_currentPage(tester), 0.0);

      await tester.tap(_inSignIn(find.text('Create an Account')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));

      // Half-way through the transition the card is between the two pages.
      expect(_currentPage(tester), greaterThan(0.0));
      expect(_currentPage(tester), lessThan(1.0));

      await tester.pumpAndSettle();
      expect(_currentPage(tester), 1.0);
      expect(_inSignUp(find.text('Sign Up')), findsOneWidget);
      expect(
        _inSignUp(
          find.text(
            'To sign up in to the application,\nenter your email and password',
          ),
        ),
        findsOneWidget,
      );
      expect(_inSignUp(find.byType(TextField)), findsNWidgets(4));

      await tester.tap(_inSignUp(find.text('Sign In')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      expect(_currentPage(tester), greaterThan(0.0));
      expect(_currentPage(tester), lessThan(1.0));

      await tester.pumpAndSettle();
      expect(_currentPage(tester), 0.0);
      expect(_inSignIn(find.text('Sign in')), findsOneWidget);
    });

    testWidgets('swiping the card left and right changes pages', (
      tester,
    ) async {
      await _pumpAuthApp(tester);
      final Finder pageView = find.byKey(
        const ValueKey<String>('auth-page-view'),
      );

      // Swipe on the empty strip between the subtitle and the fields (a drag
      // that starts on a text field belongs to the field's text selection).
      expect(pageView, findsOneWidget);
      await tester.flingFrom(
        const Offset(360, 360),
        const Offset(-300, 0),
        1200,
      );
      await tester.pumpAndSettle();
      expect(_currentPage(tester), 1.0);
      expect(_inSignUp(find.text('Sign Up')), findsOneWidget);

      await tester.flingFrom(const Offset(70, 360), const Offset(300, 0), 1200);
      await tester.pumpAndSettle();
      expect(_currentPage(tester), 0.0);
      expect(_inSignIn(find.text('Sign in')), findsOneWidget);
    });

    testWidgets('typed text survives switching tabs', (tester) async {
      await _pumpAuthApp(tester);

      await tester.enterText(
        _inSignIn(find.byType(TextField)).at(0),
        'mey@tumnenh.app',
      );
      await _openSignUp(tester);
      await tester.tap(_inSignUp(find.text('Sign In')));
      await tester.pumpAndSettle();

      expect(find.text('mey@tumnenh.app'), findsOneWidget);
    });

    testWidgets('SignUpScreen opens directly on the Sign Up page', (
      tester,
    ) async {
      await _pumpAuthApp(tester, home: const SignUpScreen());

      expect(_currentPage(tester), 1.0);
      expect(_inSignUp(find.text('Sign Up')), findsOneWidget);
    });
  });

  group('Sign Up screen', () {
    testWidgets('renders all fields and actions', (tester) async {
      await _pumpAuthApp(tester);
      await _openSignUp(tester);

      expect(_inSignUp(find.text('First Name')), findsOneWidget);
      expect(_inSignUp(find.text('Last Name')), findsOneWidget);
      expect(_inSignUp(find.text('E-mail')), findsOneWidget);
      expect(_inSignUp(find.text('Password')), findsOneWidget);
      expect(_inSignUp(find.text('Continue')), findsOneWidget);
      expect(_inSignUp(find.text('Sign In')), findsOneWidget);
      expect(_inSignUp(find.byType(TextField)), findsNWidgets(4));

      final AuthPageIndicator indicator = tester.widget<AuthPageIndicator>(
        _inSignUp(find.byType(AuthPageIndicator)),
      );
      expect(indicator.activeIndex, 2);
    });

    testWidgets('empty submit asks for every field', (tester) async {
      await _pumpAuthApp(tester);
      await _openSignUp(tester);

      await tester.tap(_inSignUp(find.text('Continue')));
      await tester.pump();

      expect(find.text('Please fill in all fields'), findsOneWidget);
    });

    testWidgets('eye button toggles password visibility', (tester) async {
      await _pumpAuthApp(tester);
      await _openSignUp(tester);

      EditableText passwordField() => tester.widget<EditableText>(
        find.descendant(
          of: find.byKey(const ValueKey<String>('sign-up-password')),
          matching: find.byType(EditableText),
        ),
      );

      expect(passwordField().obscureText, isTrue);
      expect(find.bySemanticsLabel('Show password'), findsOneWidget);

      await tester.tap(find.byType(PasswordEyeIcon));
      await tester.pump();

      expect(passwordField().obscureText, isFalse);
      expect(find.bySemanticsLabel('Hide password'), findsOneWidget);
    });
  });

  group('Slide indicator', () {
    testWidgets('green pill slides smoothly to the selected step', (
      tester,
    ) async {
      int step = 0;
      late StateSetter rebuild;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: StatefulBuilder(
                builder: (context, setState) {
                  rebuild = setState;
                  return AuthPageIndicator(activeIndex: step);
                },
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      double widthOf(int index) => tester
          .getSize(
            find.byKey(ValueKey<String>('auth-indicator-segment-$index')),
          )
          .width;
      Color colorOf(int index) {
        final Container segment = tester.widget<Container>(
          find.byKey(ValueKey<String>('auth-indicator-segment-$index')),
        );
        return (segment.decoration! as BoxDecoration).color!;
      }

      // Step 0 is active: long green pill, two grey dots.
      expect(widthOf(0), closeTo(AuthPageIndicator.activeWidth, 0.01));
      expect(widthOf(1), closeTo(AuthPageIndicator.dotWidth, 0.01));
      expect(widthOf(2), closeTo(AuthPageIndicator.dotWidth, 0.01));
      expect(colorOf(0), AuthTheme.green);
      expect(colorOf(1), AuthTheme.indicatorGrey);
      expect(tester.getSize(find.byType(AuthPageIndicator)).width, 70);

      rebuild(() => step = 2);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 160));

      // Mid-flight: the pill is sliding across the middle step and the total
      // width stays constant (no layout jump).
      expect(widthOf(2), greaterThan(AuthPageIndicator.dotWidth));
      expect(widthOf(2), lessThan(AuthPageIndicator.activeWidth));
      expect(widthOf(1), greaterThan(AuthPageIndicator.dotWidth));
      expect(tester.getSize(find.byType(AuthPageIndicator)).width, 70);

      await tester.pumpAndSettle();
      expect(widthOf(0), closeTo(AuthPageIndicator.dotWidth, 0.01));
      expect(widthOf(1), closeTo(AuthPageIndicator.dotWidth, 0.01));
      expect(widthOf(2), closeTo(AuthPageIndicator.activeWidth, 0.01));
      expect(colorOf(2), AuthTheme.green);
      expect(colorOf(1), AuthTheme.indicatorGrey);
    });
  });

  group('Responsive layout', () {
    testWidgets('caps and centres the canvas on wide screens', (tester) async {
      await _pumpAuthApp(tester, size: const Size(1200, 900));

      final Size cardSize = tester.getSize(
        find.byKey(const ValueKey<String>('auth-card')),
      );
      expect(cardSize.width, lessThanOrEqualTo(AuthTheme.maxCanvasWidth));
      expect(cardSize.width, greaterThan(400));
      expect(
        tester.getCenter(find.byKey(const ValueKey<String>('auth-card'))).dx,
        closeTo(600, 0.5),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('fits small, reference and large phone sizes', (tester) async {
      for (final Size size in <Size>[
        const Size(360, 640),
        const Size(393, 852),
        const Size(430, 932),
      ]) {
        await _pumpAuthApp(tester, size: size);

        final Finder createAccount = _inSignIn(find.text('Create an Account'));
        await tester.ensureVisible(createAccount);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        await tester.tap(createAccount);
        await tester.pumpAndSettle();
        expect(_currentPage(tester), 1.0);
        expect(tester.takeException(), isNull);

        final Finder signIn = _inSignUp(find.text('Sign In'));
        await tester.ensureVisible(signIn);
        await tester.pumpAndSettle();
        await tester.tap(signIn);
        await tester.pumpAndSettle();
        expect(_currentPage(tester), 0.0);
        expect(tester.takeException(), isNull);
      }
    });
  });
}
