import 'package:flutter/material.dart';
import 'section_2/auth_theme.dart';
import 'section_2/sign_in_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'TumNenh',
      // The auth screens are designed on light grey / white, so pin the app to
      // a light theme. Without this the app inherits the device's dark theme
      // and the scaffold renders on a dark canvas.
      theme: ThemeData(
        brightness: Brightness.light,
        useMaterial3: true,
        fontFamily: AuthTheme.fontFamily,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AuthTheme.green,
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: AuthTheme.canvas,
      ),
      themeMode: ThemeMode.light,
      home: const SignInScreen(),
    );
  }
}
