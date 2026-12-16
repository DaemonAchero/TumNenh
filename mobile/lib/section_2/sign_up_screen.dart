import 'package:flutter/material.dart';

import 'auth_flow.dart';

/// Opens the same sliding auth card directly on the Sign Up page.
class SignUpScreen extends StatelessWidget {
  const SignUpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AuthFlow(initialPage: 1);
  }
}
