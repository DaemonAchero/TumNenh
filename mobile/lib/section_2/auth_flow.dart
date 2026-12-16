import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import 'auth_pages.dart';
import 'auth_theme.dart';

/// Sliding Sign In / Sign Up flow.
///
/// The two pages live inside the white rounded card and slide horizontally
/// when the user swipes or presses "Create an Account" / "Sign In". The legal
/// footer and grey canvas stay fixed, exactly as in the mock-up.
class AuthFlow extends StatefulWidget {
  const AuthFlow({super.key, this.initialPage = 0});

  /// 0 = Sign In, 1 = Sign Up.
  final int initialPage;

  @override
  State<AuthFlow> createState() => _AuthFlowState();
}

class _AuthFlowState extends State<AuthFlow> {
  static const Duration _slideDuration = Duration(milliseconds: 380);

  late final PageController _pageController;
  late int _page;

  @override
  void initState() {
    super.initState();
    _page = widget.initialPage.clamp(0, 1);
    _pageController = PageController(initialPage: _page);
  }

  @override
  void didUpdateWidget(covariant AuthFlow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialPage != widget.initialPage) {
      final int next = widget.initialPage.clamp(0, 1);
      if (next != _page) {
        _page = next;
        if (_pageController.hasClients) {
          _pageController.jumpToPage(next);
        }
      }
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToPage(int page) {
    FocusManager.instance.primaryFocus?.unfocus();
    if (!_pageController.hasClients) {
      setState(() => _page = page);
      return;
    }
    if ((_pageController.page ?? _page.toDouble()).round() == page) {
      return;
    }
    _pageController.animateToPage(
      page,
      duration: _slideDuration,
      curve: Curves.easeOutCubic,
    );
  }

  void _handlePageChanged(int page) {
    if (page != _page) {
      setState(() => _page = page);
    }
  }

  void _showInfo(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AuthTheme.canvas,
      resizeToAvoidBottomInset: true,
      body: AuthDesignScope(
        builder: (context, designHeight) {
          final double cardHeight =
              designHeight - AuthTheme.cardTop - AuthTheme.footerHeight;

          return Stack(
            children: <Widget>[
              Positioned(
                left: AuthTheme.cardSide,
                top: AuthTheme.cardTop,
                width: AuthTheme.cardWidth,
                height: cardHeight,
                child: ClipRRect(
                  key: const ValueKey<String>('auth-card'),
                  borderRadius: BorderRadius.circular(AuthTheme.cardRadius),
                  child: ColoredBox(
                    color: AuthTheme.white,
                    child: PageView(
                      key: const ValueKey<String>('auth-page-view'),
                      controller: _pageController,
                      onPageChanged: _handlePageChanged,
                      physics: const PageScrollPhysics(
                        parent: ClampingScrollPhysics(),
                      ),
                      scrollBehavior: const _AuthPageScrollBehavior(),
                      children: <Widget>[
                        SignInPage(
                          onCreateAccount: () => _goToPage(1),
                          onForgotPassword: () =>
                              _showInfo('Password reset is not available yet'),
                        ),
                        SignUpPage(onSignIn: () => _goToPage(0)),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                top: designHeight - AuthTheme.footerHeight,
                height: AuthTheme.footerHeight,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: TermsFooter(
                      onTermSheetTap: () =>
                          _showInfo('Term Sheet is not available yet'),
                      onPrivacyPolicyTap: () =>
                          _showInfo('Privacy Policy is not available yet'),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Lets the page view be dragged with a mouse / trackpad as well as touch
/// (useful when the app runs on web or desktop) and keeps scrollbars hidden.
class _AuthPageScrollBehavior extends ScrollBehavior {
  const _AuthPageScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => const <PointerDeviceKind>{
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.stylus,
    PointerDeviceKind.invertedStylus,
    PointerDeviceKind.trackpad,
    PointerDeviceKind.unknown,
  };

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    return child;
  }

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    return child;
  }
}
