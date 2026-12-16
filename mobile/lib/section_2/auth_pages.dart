import 'package:flutter/material.dart';

import 'auth_theme.dart';

// -----------------------------------------------------------------------------
// Layout metrics for the two pages, relative to the top-left of the white card.
// Values come straight from the 430 x 932 mock-up.
// -----------------------------------------------------------------------------

class _SignInMetrics {
  const _SignInMetrics._();

  static const double logoTop = 109.0;
  static const double indicatorTop = 180.0;
  static const double titleTop = 210.5;
  static const double subtitleTop = 286.0;
  static const double emailTop = 391.5;
  static const double passwordTop = 479.5;
  static const double forgotTop = 555.0;
  static const double primaryButtonTop = 619.4;
  static const double dividerTop = 703.0;
  static const double secondaryButtonTop = 755.7;
}

class _SignUpMetrics {
  const _SignUpMetrics._();

  static const double logoTop = 77.0;
  static const double indicatorTop = 147.0;
  static const double titleTop = 176.5;
  static const double subtitleTop = 253.0;
  static const double nameTop = 366.6;
  static const double emailTop = 439.2;
  static const double passwordTop = 519.5;
  static const double primaryButtonTop = 614.9;
  static const double dividerTop = 696.5;
  static const double secondaryButtonTop = 751.2;
}

// -----------------------------------------------------------------------------
// Sign In page
// -----------------------------------------------------------------------------

/// The Sign In page content shown inside the white card.
class SignInPage extends StatefulWidget {
  const SignInPage({
    super.key,
    required this.onCreateAccount,
    this.onForgotPassword,
  });

  /// Called when "Create an Account" is pressed. The parent slides to Sign Up.
  final VoidCallback onCreateAccount;

  /// Called when "Forgot Password?" is pressed.
  final VoidCallback? onForgotPassword;

  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage>
    with AutomaticKeepAliveClientMixin<SignInPage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _continue() {
    final String email = _emailController.text.trim();
    final String password = _passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      _showMessage('Please enter both email and password');
      return;
    }

    // TODO: wire up authentication with the backend API.
    FocusScope.of(context).unfocus();
    _showMessage('Signing in as $email...');
  }

  void _forgotPassword() {
    if (widget.onForgotPassword != null) {
      widget.onForgotPassword!();
      return;
    }
    _showMessage('Password reset is not available yet');
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final double contentLeft = (AuthTheme.cardWidth - AuthTheme.fieldWidth) / 2;
    final double buttonLeft = (AuthTheme.cardWidth - AuthTheme.buttonWidth) / 2;
    final double dividerLeft =
        (AuthTheme.cardWidth - AuthTheme.dividerWidth) / 2;

    return Stack(
      children: <Widget>[
        Positioned(
          top: _SignInMetrics.logoTop,
          left: AuthTheme.cardWidth / 2 + AuthTheme.logoOffset - 24,
          child: const AuthLogo(),
        ),
        Positioned(
          top: _SignInMetrics.indicatorTop,
          left:
              AuthTheme.cardWidth / 2 +
              AuthTheme.indicatorOffset -
              AuthPageIndicator.totalWidth / 2,
          child: const AuthPageIndicator(activeIndex: 2),
        ),
        Positioned(
          top: _SignInMetrics.titleTop,
          left: 0,
          right: 0,
          child: Padding(
            padding: const EdgeInsets.only(left: AuthTheme.topGroupOffset * 2),
            child: Text(
              'Sign in',
              textAlign: TextAlign.center,
              style: AuthTheme.titleStyle,
            ),
          ),
        ),
        Positioned(
          top: _SignInMetrics.subtitleTop,
          left: 0,
          right: 0,
          child: Padding(
            padding: const EdgeInsets.only(left: AuthTheme.topGroupOffset * 2),
            child: Text(
              'To sign in to the application, enter\nyour email and password',
              textAlign: TextAlign.center,
              style: AuthTheme.subtitleStyle,
            ),
          ),
        ),
        Positioned(
          top: _SignInMetrics.emailTop,
          left: contentLeft,
          width: AuthTheme.fieldWidth,
          child: AuthTextField(
            key: const ValueKey<String>('sign-in-email'),
            controller: _emailController,
            hint: 'E-mail',
            leading: const EnvelopeIcon(),
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autofillHints: const <String>[AutofillHints.email],
            enableSuggestions: false,
            autocorrect: false,
          ),
        ),
        Positioned(
          top: _SignInMetrics.passwordTop,
          left: contentLeft,
          width: AuthTheme.fieldWidth,
          child: AuthTextField(
            key: const ValueKey<String>('sign-in-password'),
            controller: _passwordController,
            hint: 'Password',
            leading: const EnvelopeIcon(),
            obscureText: true,
            textInputAction: TextInputAction.done,
            autofillHints: const <String>[AutofillHints.password],
            enableSuggestions: false,
            autocorrect: false,
            onSubmitted: (_) => _continue(),
          ),
        ),
        Positioned(
          top: _SignInMetrics.forgotTop,
          left: 0,
          right: 0,
          child: Padding(
            padding: const EdgeInsets.only(left: AuthTheme.forgotOffset * 2),
            child: Center(
              child: AuthTextAction(
                label: 'Forgot Password?',
                onTap: _forgotPassword,
              ),
            ),
          ),
        ),
        Positioned(
          top: _SignInMetrics.primaryButtonTop,
          left: buttonLeft,
          child: AuthButton(label: 'Continue', onPressed: _continue),
        ),
        Positioned(
          top: _SignInMetrics.dividerTop,
          left: dividerLeft + AuthTheme.dividerOffset,
          child: const LabelDivider(label: 'Don’t have account?'),
        ),
        Positioned(
          top: _SignInMetrics.secondaryButtonTop,
          left: buttonLeft,
          child: AuthButton(
            label: 'Create an Account',
            primary: false,
            onPressed: widget.onCreateAccount,
          ),
        ),
      ],
    );
  }
}

// -----------------------------------------------------------------------------
// Sign Up page
// -----------------------------------------------------------------------------

/// The Sign Up page content shown inside the white card.
class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key, required this.onSignIn});

  /// Called when "Sign In" is pressed. The parent slides back to Sign In.
  final VoidCallback onSignIn;

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage>
    with AutomaticKeepAliveClientMixin<SignUpPage> {
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _continue() {
    final String firstName = _firstNameController.text.trim();
    final String lastName = _lastNameController.text.trim();
    final String email = _emailController.text.trim();
    final String password = _passwordController.text;

    if (firstName.isEmpty ||
        lastName.isEmpty ||
        email.isEmpty ||
        password.isEmpty) {
      _showMessage('Please fill in all fields');
      return;
    }

    // TODO: wire up registration with the backend API.
    FocusScope.of(context).unfocus();
    _showMessage('Creating account for $email...');
  }

  void _togglePasswordVisibility() {
    setState(() {
      _obscurePassword = !_obscurePassword;
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final double contentLeft = (AuthTheme.cardWidth - AuthTheme.fieldWidth) / 2;
    final double buttonLeft = (AuthTheme.cardWidth - AuthTheme.buttonWidth) / 2;
    final double dividerLeft =
        (AuthTheme.cardWidth - AuthTheme.dividerWidth) / 2;

    const Radius outerRadius = Radius.circular(AuthTheme.fieldRadius);

    return Stack(
      children: <Widget>[
        Positioned(
          top: _SignUpMetrics.logoTop,
          left: AuthTheme.cardWidth / 2 + AuthTheme.logoOffset - 24,
          child: const AuthLogo(),
        ),
        Positioned(
          top: _SignUpMetrics.indicatorTop,
          left:
              AuthTheme.cardWidth / 2 +
              AuthTheme.indicatorOffset -
              AuthPageIndicator.totalWidth / 2,
          child: const AuthPageIndicator(activeIndex: 2),
        ),
        Positioned(
          top: _SignUpMetrics.titleTop,
          left: 0,
          right: 0,
          child: Padding(
            padding: const EdgeInsets.only(left: AuthTheme.topGroupOffset * 2),
            child: Text(
              'Sign Up',
              textAlign: TextAlign.center,
              style: AuthTheme.titleStyle,
            ),
          ),
        ),
        Positioned(
          top: _SignUpMetrics.subtitleTop,
          left: 0,
          right: 0,
          child: Padding(
            padding: const EdgeInsets.only(left: AuthTheme.topGroupOffset * 2),
            child: Text(
              'To sign up in to the application,\nenter your email and password',
              textAlign: TextAlign.center,
              style: AuthTheme.subtitleStyle,
            ),
          ),
        ),
        Positioned(
          top: _SignUpMetrics.nameTop,
          left: contentLeft,
          width: AuthTheme.fieldWidth,
          height: AuthTheme.fieldHeight,
          child: Row(
            children: <Widget>[
              Expanded(
                child: AuthTextField(
                  key: const ValueKey<String>('sign-up-first-name'),
                  controller: _firstNameController,
                  hint: 'First Name',
                  borderRadius: const BorderRadius.only(
                    topLeft: outerRadius,
                    bottomLeft: outerRadius,
                  ),
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  autofillHints: const <String>[AutofillHints.givenName],
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: AuthTextField(
                  key: const ValueKey<String>('sign-up-last-name'),
                  controller: _lastNameController,
                  hint: 'Last Name',
                  borderRadius: const BorderRadius.only(
                    topRight: outerRadius,
                    bottomRight: outerRadius,
                  ),
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  autofillHints: const <String>[AutofillHints.familyName],
                ),
              ),
            ],
          ),
        ),
        Positioned(
          top: _SignUpMetrics.emailTop,
          left: contentLeft,
          width: AuthTheme.fieldWidth,
          child: AuthTextField(
            key: const ValueKey<String>('sign-up-email'),
            controller: _emailController,
            hint: 'E-mail',
            leading: const EnvelopeIcon(),
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autofillHints: const <String>[AutofillHints.email],
            enableSuggestions: false,
            autocorrect: false,
          ),
        ),
        Positioned(
          top: _SignUpMetrics.passwordTop,
          left: contentLeft,
          width: AuthTheme.fieldWidth,
          child: AuthTextField(
            key: const ValueKey<String>('sign-up-password'),
            controller: _passwordController,
            hint: 'Password',
            leading: const KeyholeIcon(),
            trailing: Semantics(
              button: true,
              label: _obscurePassword ? 'Show password' : 'Hide password',
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _togglePasswordVisibility,
                child: PasswordEyeIcon(visible: !_obscurePassword),
              ),
            ),
            obscureText: _obscurePassword,
            textInputAction: TextInputAction.done,
            autofillHints: const <String>[AutofillHints.newPassword],
            enableSuggestions: false,
            autocorrect: false,
            onSubmitted: (_) => _continue(),
          ),
        ),
        Positioned(
          top: _SignUpMetrics.primaryButtonTop,
          left: buttonLeft,
          child: AuthButton(label: 'Continue', onPressed: _continue),
        ),
        Positioned(
          top: _SignUpMetrics.dividerTop,
          left: dividerLeft + AuthTheme.dividerOffset,
          child: const LabelDivider(label: 'Don’t have account?'),
        ),
        Positioned(
          top: _SignUpMetrics.secondaryButtonTop,
          left: buttonLeft,
          child: AuthButton(
            label: 'Sign In',
            primary: false,
            onPressed: widget.onSignIn,
          ),
        ),
      ],
    );
  }
}
