import 'package:flutter/material.dart';

import 'auth_flow.dart';

/// Entry point for the authentication screens, opening on Sign In.
///
/// Sign In and Sign Up are two pages of the same sliding card, so swiping or
/// pressing "Create an Account" animates between them.
class SignInScreen extends StatelessWidget {
  const SignInScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AuthFlow(initialPage: 0);
  }
}
