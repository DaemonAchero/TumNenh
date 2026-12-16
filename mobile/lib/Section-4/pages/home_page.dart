import 'package:flutter/material.dart';
import 'package:mobile/Section-4/reuseable-widget/balance_section.dart';
import 'package:mobile/Section-4/reuseable-widget/profile_card.dart';
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [

          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFF55B000),
                  Color(0xFF8BEA32),
                  Colors.white,
                ],
                stops: [0.0, 0.35, 0.8],
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                SizedBox(height: 30,),
                profileCard(),
                SizedBox(height: 15,),
                balanceSection(),
                // Search bar
                // Food categories
                // Food products
              ],
            ),
          ),

          // White rounded section
          Positioned(
            top: 300,
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(60),
                    topRight: Radius.circular(60),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.white.withOpacity(0.9),
                      blurRadius: 50,
                      spreadRadius: 20,
                      offset: const Offset(0, -10),
                    ),
                  ],
                ),
                 // Your content here

            ),

          ),
        ],
      ),
    );
  }
}
