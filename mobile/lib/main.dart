import 'package:flutter/material.dart';

import 'package:mobile/Section-3/account_verification_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      // Change this one line to switch the screen the app opens with:
      //home: ForgotPasswordScreen(),
      home: AccountVerificationScreen(),
    );
  }
}
