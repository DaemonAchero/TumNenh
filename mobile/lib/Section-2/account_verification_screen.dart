import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'forgot_password_screen.dart';

// ---------------------------------------------------------------------------
// Shared palette for the Section-2 auth screens.
// ---------------------------------------------------------------------------
const Color _kGreen = Color(0xFF7ED321);
const Color _kInk = Color(0xFF111111);
const Color _kButtonBlack = Color(0xFF1A1A1A);
const Color _kCodeBoxGrey = Color(0xFFE3E3E3);
const Color _kHintGrey = Color(0xFF6E6E6E);
const Color _kErrorRed = Color(0xFFE5484D);
const Color _kLinkGreen = Color(0xFF55B000);

// ---------------------------------------------------------------------------
// Run this screen on its own:
//   flutter run -t lib/Section-2/account_verification_screen.dart
// ---------------------------------------------------------------------------
void main() => runApp(const _StandaloneApp());

class _StandaloneApp extends StatelessWidget {
  const _StandaloneApp();

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: AccountVerificationScreen(),
    );
  }
}

/// "Confirm Your Email" / account verification (OTP) screen.
///
/// Matches the mock-up: green circular back button, centred title, e-mail hint,
/// five code boxes, resend countdown, error message, black pill "Continue"
/// button and the legal footer.
class AccountVerificationScreen extends StatefulWidget {
  const AccountVerificationScreen({
    super.key,
    this.email = 'imboravath@gmail.com',
    this.codeLength = 5,
    this.resendSeconds = 30,
    this.expectedCode = '12345',
    this.onContinue,
    this.onResend,
  });

  /// Address shown under the title.
  final String email;

  /// Number of code boxes to render.
  final int codeLength;

  /// Seconds before the code can be resent.
  final int resendSeconds;

  /// The code that is accepted. In a real app this would come from your
  /// backend; the default makes the screen testable on its own.
  final String expectedCode;

  /// Called with the entered code when "Continue" is pressed and the code is
  /// correct.
  final ValueChanged<String>? onContinue;

  /// Called when the user taps "Resend Code".
  final VoidCallback? onResend;

  @override
  State<AccountVerificationScreen> createState() =>
      _AccountVerificationScreenState();
}

class _AccountVerificationScreenState extends State<AccountVerificationScreen> {
  late final List<TextEditingController> _controllers;
  late final List<FocusNode> _focusNodes;
  Timer? _timer;
  late int _secondsLeft;
  bool _showError = false;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(
      widget.codeLength,
      (_) => TextEditingController(),
    );
    _focusNodes = List.generate(widget.codeLength, (_) => FocusNode());
    _startCountdown();
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (final controller in _controllers) {
      controller.dispose();
    }
    for (final node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  void _startCountdown() {
    _timer?.cancel();
    _secondsLeft = widget.resendSeconds;
    if (_secondsLeft <= 0) return;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        _secondsLeft = _secondsLeft > 0 ? _secondsLeft - 1 : 0;
      });
      if (_secondsLeft == 0) timer.cancel();
    });
  }

  String get _code => _controllers.map((controller) => controller.text).join();

  void _onCodeChanged(int index, String value) {
    if (value.isNotEmpty) {
      if (index < widget.codeLength - 1) {
        _focusNodes[index + 1].requestFocus();
      } else {
        _focusNodes[index].unfocus();
      }
    } else if (index > 0) {
      _focusNodes[index - 1].requestFocus();
    }
    setState(() {
      // Clear the error as soon as the user starts fixing the code.
      _showError = false;
    });
  }

  void _handleContinue() {
    final messenger = ScaffoldMessenger.of(context);
    if (_code.length < widget.codeLength) {
      setState(() => _showError = false);
      messenger.showSnackBar(
        const SnackBar(content: Text('Please enter the complete code.')),
      );
      return;
    }
    if (_code != widget.expectedCode) {
      // Wrong code: show the red message briefly, then go to the Reset
      // Password screen so the user can request a new code and try again.
      setState(() => _showError = true);
      Future.delayed(const Duration(milliseconds: 700), () {
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute<void>(
            builder: (_) => const ForgotPasswordScreen(),
          ),
        );
      });
      return;
    }
    setState(() => _showError = false);
    if (widget.onContinue != null) {
      widget.onContinue!(_code);
      return;
    }
    // No callback supplied: the code is accepted. Return to the previous
    // screen if there is one, otherwise confirm on this screen.
    if (Navigator.canPop(context)) {
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Code verified')),
      );
    }
  }

  void _handleResend() {
    if (_secondsLeft > 0) return;
    widget.onResend?.call();
    setState(() => _showError = false);
    _startCountdown();
    setState(() {});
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
          child: _CircleBackButton(onTap: () => Navigator.maybePop(context)),
        ),
        const SizedBox(height: 26),
        const Text(
          'Confirm Your\nEmail',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 28,
            height: 1.28,
            fontWeight: FontWeight.w700,
            color: _kInk,
          ),
        ),
        const SizedBox(height: 14),
        Text(
          'Please enter the code we sent to\n${widget.email}',
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 12.5,
            height: 1.55,
            color: _kHintGrey,
          ),
        ),
        const SizedBox(height: 30),
        _buildCodeRow(),
        const SizedBox(height: 26),
        GestureDetector(
          onTap: _handleResend,
          behavior: HitTestBehavior.opaque,
          child: Text(
            _secondsLeft > 0 ? 'Resend in ${_secondsLeft}s' : 'Resend Code',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
              color: _secondsLeft > 0 ? _kHintGrey : _kLinkGreen,
            ),
          ),
        ),
        if (_showError) ...[
          const SizedBox(height: 12),
          const Text(
            'Incorrect Code Please Try Again',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: _kErrorRed,
            ),
          ),
        ],
        const SizedBox(height: 30),
        _buildContinueButton(),
      ],
    );
  }

  Widget _buildCodeRow() {
    final children = <Widget>[];
    for (var index = 0; index < widget.codeLength; index++) {
      if (index > 0) children.add(const SizedBox(width: 14));
      children.add(Expanded(child: _buildCodeBox(index)));
    }
    return Row(children: children);
  }

  Widget _buildCodeBox(int index) {
    return SizedBox(
      height: 64,
      child: TextField(
        controller: _controllers[index],
        focusNode: _focusNodes[index],
        keyboardType: TextInputType.number,
        textAlign: TextAlign.center,
        maxLines: 1,
        cursorColor: _kInk,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(1),
        ],
        style: const TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w600,
          color: _kInk,
        ),
        decoration: InputDecoration(
          counterText: '',
          filled: true,
          fillColor: _kCodeBoxGrey,
          isDense: true,
          contentPadding: EdgeInsets.zero,
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: _kGreen, width: 1.6),
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide.none,
          ),
        ),
        onChanged: (value) => _onCodeChanged(index, value),
      ),
    );
  }

  Widget _buildContinueButton() {
    return SizedBox(
      height: 60,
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
