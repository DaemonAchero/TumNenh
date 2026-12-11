import 'package:flutter/material.dart';
import 'auth_theme.dart';
import 'sign_up_screen.dart';

/// Sign In screen matching the Figma design.
class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _continue() {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter both email and password')),
      );
      return;
    }

    // TODO: wire up authentication with the backend API.
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Signing in as $email...')),
    );
  }

  void _goToSignUp() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const SignUpScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AuthTheme.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AuthTheme.pagePadding,
            vertical: 32,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const AuthLogo(),
              const SizedBox(height: 16),
              const PageIndicator(activeIndex: 2),
              const SizedBox(height: 24),
              const Text(
                'Sign in',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: AuthTheme.black,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'To sign in to the application, enter\nyour email and password',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: AuthTheme.grey700,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 40),
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: AuthTheme.inputDecoration(
                  hint: 'E-mail',
                  prefixIcon: const Icon(Icons.email_outlined,
                      color: AuthTheme.grey500, size: 20),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _passwordController,
                obscureText: true,
                decoration: AuthTheme.inputDecoration(
                  hint: 'Password',
                  prefixIcon: const Icon(Icons.lock_outline,
                      color: AuthTheme.grey500, size: 20),
                ),
              ),
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.center,
                child: TextButton(
                  onPressed: () {
                    // TODO: navigate to forgot password screen.
                  },
                  style: TextButton.styleFrom(
                    foregroundColor: AuthTheme.black,
                    padding: EdgeInsets.zero,
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text(
                    'Forgot Password?',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              PrimaryButton(label: 'Continue', onPressed: _continue),
              const SizedBox(height: 24),
              const LabelDivider(label: "Don't have account?"),
              const SizedBox(height: 16),
              SecondaryButton(
                label: 'Create an Account',
                onPressed: _goToSignUp,
              ),
              const SizedBox(height: 24),
              const TermsFooter(),
            ],
          ),
        ),
      ),
    );
  }
}
