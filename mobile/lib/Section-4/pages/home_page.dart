import 'package:flutter/material.dart';
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF55B000),
              Color(0xFF8BEA32),
              Color(0xFFFFFFFF),
            ],
            stops: [0.0, 0.15, 0.35],
          ),
        ),
        //child:
    );
  }
}
