import 'package:flutter/material.dart';
import 'auth_theme.dart';
import 'sign_in_screen.dart';

/// Sign Up screen matching the Figma design.
class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _continue() {
    final firstName = _firstNameController.text.trim();
    final lastName = _lastNameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (firstName.isEmpty ||
        lastName.isEmpty ||
        email.isEmpty ||
        password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill in all fields')),
      );
      return;
    }

    // TODO: wire up registration with the backend API.
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Creating account for $email...')),
    );
  }

  void _goToSignIn() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const SignInScreen()),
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
                'Sign Up',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: AuthTheme.black,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'To sign up in to the application,\nenter your email and password',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: AuthTheme.grey700,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 40),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _firstNameController,
                      decoration: AuthTheme.inputDecoration(hint: 'First Name'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _lastNameController,
                      decoration: AuthTheme.inputDecoration(hint: 'Last Name'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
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
                obscureText: _obscurePassword,
                decoration: AuthTheme.inputDecoration(
                  hint: 'Password',
                  prefixIcon: const Icon(Icons.lock_outline,
                      color: AuthTheme.grey500, size: 20),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: AuthTheme.grey500,
                      size: 20,
                    ),
                    onPressed: () {
                      setState(() {
                        _obscurePassword = !_obscurePassword;
                      });
                    },
                  ),
                ),
              ),
              const SizedBox(height: 24),
              PrimaryButton(label: 'Continue', onPressed: _continue),
              const SizedBox(height: 24),
              const LabelDivider(label: "Don't have account?"),
              const SizedBox(height: 16),
              SecondaryButton(label: 'Sign In', onPressed: _goToSignIn),
              const SizedBox(height: 24),
              const TermsFooter(),
            ],
          ),
        ),
      ),
    );
  }
}
