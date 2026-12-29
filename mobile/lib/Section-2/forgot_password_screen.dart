import 'package:flutter/material.dart';

import 'account_verification_screen.dart';

// ---------------------------------------------------------------------------
// Shared palette for the Section-2 auth screens.
// ---------------------------------------------------------------------------
const Color _kGreen = Color(0xFF7ED321);
const Color _kInk = Color(0xFF111111);
const Color _kButtonBlack = Color(0xFF1A1A1A);
const Color _kFieldGrey = Color(0xFFEDEDED);
const Color _kHintGrey = Color(0xFF6E6E6E);
const Color _kLinkGreen = Color(0xFF55B000);

// ---------------------------------------------------------------------------
// Run this screen on its own:
//   flutter run -t lib/Section-2/forgot_password_screen.dart
// ---------------------------------------------------------------------------
void main() => runApp(const _StandaloneApp());

class _StandaloneApp extends StatelessWidget {
  const _StandaloneApp();

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: ForgotPasswordScreen(),
    );
  }
}

/// "Reset Password" screen.
///
/// Matches the mock-up: green circular back button, centred title, helper
/// subtitle, two rounded grey fields (e-mail + new password with reveal
/// toggle), black pill "Continue" button and the legal footer.
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key, this.onContinue, this.onBack});

  /// Called with the entered e-mail and new password when "Continue" is pressed.
  final void Function(String email, String password)? onContinue;

  /// Optional override for the back button. Defaults to `Navigator.maybePop`.
  final VoidCallback? onBack;

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final FocusNode _emailFocus = FocusNode();
  final FocusNode _passwordFocus = FocusNode();

  bool _obscurePassword = true;
  String? _emailError;
  String? _passwordError;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  bool _isValidEmail(String value) {
    return RegExp(r'^[\w.+-]+@[\w-]+\.[\w.-]+$').hasMatch(value.trim());
  }

  Future<void> _handleContinue() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    setState(() {
      _emailError = _isValidEmail(email)
          ? null
          : 'Enter a valid e-mail address';
      _passwordError = password.length >= 6
          ? null
          : 'Password must be at least 6 characters';
    });

    if (_emailError != null || _passwordError != null) return;

    if (widget.onContinue != null) {
      widget.onContinue!(email, password);
      return;
    }

    // No callback supplied (e.g. running this file standalone):
    // start a fresh verification step with the address the user typed.
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute<void>(
        builder: (_) => AccountVerificationScreen(email: email),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildContent(),
                      const SizedBox(height: 24),
                      const _LegalFooter(),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: _CircleBackButton(
            onTap: widget.onBack ?? () => Navigator.maybePop(context),
          ),
        ),
        const SizedBox(height: 26),
        const Text(
          'Reset Password',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 28,
            height: 1.28,
            fontWeight: FontWeight.w700,
            color: _kInk,
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Enter your email and New\nPassword to Sign In Again',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12.5, height: 1.55, color: _kHintGrey),
        ),
        const SizedBox(height: 30),
        _buildEmailField(),
        const SizedBox(height: 16),
        _buildPasswordField(),
        const SizedBox(height: 28),
        _buildContinueButton(),
      ],
    );
  }

  Widget _buildEmailField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 54,
          child: TextField(
            controller: _emailController,
            focusNode: _emailFocus,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            cursorColor: _kInk,
            style: const TextStyle(fontSize: 13.5, color: _kInk),
            decoration: _fieldDecoration(
              hint: 'E-mail',
              prefixIcon: Icons.mail_outline,
              hasError: _emailError != null,
            ),
            onChanged: (_) {
              if (_emailError != null) setState(() => _emailError = null);
            },
            onSubmitted: (_) => _passwordFocus.requestFocus(),
          ),
        ),
        if (_emailError != null) _buildErrorText(_emailError!),
      ],
    );
  }

  Widget _buildPasswordField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 54,
          child: TextField(
            controller: _passwordController,
            focusNode: _passwordFocus,
            obscureText: _obscurePassword,
            textInputAction: TextInputAction.done,
            cursorColor: _kInk,
            style: const TextStyle(fontSize: 13.5, color: _kInk),
            decoration: _fieldDecoration(
              hint: 'New Password',
              prefixIcon: Icons.lock_outline,
              hasError: _passwordError != null,
              suffix: GestureDetector(
                onTap: () =>
                    setState(() => _obscurePassword = !_obscurePassword),
                behavior: HitTestBehavior.opaque,
                child: Padding(
                  padding: const EdgeInsets.only(right: 16, left: 8),
                  child: Icon(
                    _obscurePassword
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    size: 18,
                    color: _kHintGrey,
                  ),
                ),
              ),
            ),
            onChanged: (_) {
              if (_passwordError != null) setState(() => _passwordError = null);
            },
            onSubmitted: (_) => _handleContinue(),
          ),
        ),
        if (_passwordError != null) _buildErrorText(_passwordError!),
      ],
    );
  }

  InputDecoration _fieldDecoration({
    required String hint,
    required IconData prefixIcon,
    required bool hasError,
    Widget? suffix,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        fontSize: 13,
        color: _kHintGrey,
        fontWeight: FontWeight.w400,
      ),
      prefixIcon: Icon(prefixIcon, size: 18, color: _kHintGrey),
      prefixIconConstraints: const BoxConstraints(minWidth: 46, minHeight: 46),
      suffixIcon: suffix,
      suffixIconConstraints: const BoxConstraints(minWidth: 46, minHeight: 46),
      filled: true,
      fillColor: _kFieldGrey,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(vertical: 17),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(28),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(28),
        borderSide: BorderSide(
          color: hasError ? const Color(0xFFE5484D) : _kGreen,
          width: 1.6,
        ),
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(28),
        borderSide: BorderSide.none,
      ),
    );
  }

  Widget _buildErrorText(String message) {
    return Padding(
      padding: const EdgeInsets.only(left: 18, top: 6),
      child: Text(
        message,
        style: const TextStyle(fontSize: 11, color: Color(0xFFE5484D)),
      ),
    );
  }

  Widget _buildContinueButton() {
    return SizedBox(
      height: 54,
      child: ElevatedButton(
        onPressed: _handleContinue,
        style: ElevatedButton.styleFrom(
          backgroundColor: _kButtonBlack,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
        ),
        child: const Text(
          'Continue',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Re-usable pieces (kept private to this file).
// ---------------------------------------------------------------------------

/// Bright green circular back button used by the Section-2 screens.
class _CircleBackButton extends StatelessWidget {
  const _CircleBackButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: _kGreen,
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: const SizedBox(
          width: 42,
          height: 42,
          child: Icon(Icons.arrow_back, size: 20, color: Colors.white),
        ),
      ),
    );
  }
}

/// "By clicking Continue, I have read and agree with the Term Sheet,
/// Privacy Policy" footer.
class _LegalFooter extends StatelessWidget {
  const _LegalFooter();

  @override
  Widget build(BuildContext context) {
    const linkStyle = TextStyle(
      fontSize: 11.5,
      height: 1.55,
      color: _kLinkGreen,
      fontWeight: FontWeight.w600,
      decoration: TextDecoration.underline,
      decorationColor: _kLinkGreen,
    );

    return const Text.rich(
      TextSpan(
        style: TextStyle(
          fontSize: 11.5,
          height: 1.55,
          color: Color(0xFF9A9A9A),
        ),
        children: [
          TextSpan(
            text:
                'By clicking \u201cContinue\u201d, I have read and agree\nwith the ',
          ),
          TextSpan(text: 'Term Sheet', style: linkStyle),
          TextSpan(text: ', '),
          TextSpan(text: 'Privacy Policy', style: linkStyle),
        ],
      ),
      textAlign: TextAlign.center,
    );
  }
}
