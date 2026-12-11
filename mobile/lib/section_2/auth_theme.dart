import 'package:flutter/material.dart';

/// Shared colors and widgets for the Sign In / Sign Up screens.
class AuthTheme {
  AuthTheme._();

  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF1A1A1A);
  static const Color green = Color(0xFFA4E939);
  static const Color grey100 = Color(0xFFF5F5F5);
  static const Color grey300 = Color(0xFFD9D9D9);
  static const Color grey500 = Color(0xFF9E9E9E);
  static const Color grey700 = Color(0xFF616161);

  static const double pagePadding = 24.0;
  static const double inputRadius = 14.0;
  static const double buttonRadius = 28.0;

  static InputDecoration inputDecoration({
    required String hint,
    Widget? prefixIcon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: grey500, fontSize: 14),
      prefixIcon: prefixIcon,
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: grey100,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(inputRadius),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(inputRadius),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(inputRadius),
        borderSide: const BorderSide(color: green, width: 1.5),
      ),
    );
  }
}

/// Green mascot logo shown at the top of auth screens.
class AuthLogo extends StatelessWidget {
  const AuthLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 72,
      height: 72,
      decoration: BoxDecoration(
        color: AuthTheme.green,
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Icon(
        Icons.fastfood,
        color: AuthTheme.white,
        size: 36,
      ),
    );
  }
}

/// Three-dot page indicator used in the auth header.
class PageIndicator extends StatelessWidget {
  const PageIndicator({super.key, required this.activeIndex});

  final int activeIndex;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(3, (index) {
        final bool isActive = index == activeIndex;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: isActive ? 24 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: isActive ? AuthTheme.green : AuthTheme.grey300,
            borderRadius: BorderRadius.circular(4),
          ),
        );
      }),
    );
  }
}

/// Primary black action button.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({super.key, required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AuthTheme.black,
          foregroundColor: AuthTheme.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AuthTheme.buttonRadius),
          ),
        ),
        child: Text(
          label,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

/// Secondary grey action button.
class SecondaryButton extends StatelessWidget {
  const SecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AuthTheme.grey300,
          foregroundColor: AuthTheme.black,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AuthTheme.buttonRadius),
          ),
        ),
        child: Text(
          label,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

/// Divider with centred label.
class LabelDivider extends StatelessWidget {
  const LabelDivider({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: Divider(color: AuthTheme.grey300)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            label,
            style: const TextStyle(color: AuthTheme.grey700, fontSize: 13),
          ),
        ),
        const Expanded(child: Divider(color: AuthTheme.grey300)),
      ],
    );
  }
}

/// Terms footer shown at the bottom of auth screens.
class TermsFooter extends StatelessWidget {
  const TermsFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return RichText(
      textAlign: TextAlign.center,
      text: const TextSpan(
        style: TextStyle(color: AuthTheme.grey500, fontSize: 11, height: 1.4),
        children: [
          TextSpan(text: 'By clicking "Continue", I have read and agree\nwith the '),
          TextSpan(
            text: 'Term Sheet',
            style: TextStyle(
              color: AuthTheme.black,
              decoration: TextDecoration.underline,
              fontWeight: FontWeight.w500,
            ),
          ),
          TextSpan(text: ', '),
          TextSpan(
            text: 'Privacy Policy',
            style: TextStyle(
              color: AuthTheme.black,
              decoration: TextDecoration.underline,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
