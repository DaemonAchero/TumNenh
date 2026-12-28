import 'package:flutter/material.dart';
import 'package:mobile/Section-4/pages/home_page.dart';
import 'package:mobile/Section-4/reuseable-widget/balance_section.dart';
import 'package:mobile/Section-4/reuseable-widget/profile_card.dart';
import 'package:mobile/Section-4/reuseable-widget/search_section.dart';
void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(
        fontFamily: 'AppleFonts',
      ),
      debugShowCheckedModeBanner: false,
      home: HomePage(),
    );
  }
}
