
import 'package:flutter/material.dart';
import 'package:mobile/Section-4/reuseable-widget/balance_section.dart';
import 'package:mobile/Section-4/reuseable-widget/profile_card.dart';
import 'package:mobile/Section-4/reuseable-widget/search_section.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [

          // 1. Green gradient background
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

          // 2. White rounded background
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
            ),
          ),

          // 3. Main page content
          SafeArea(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 30),

                  profileCard(),

                  const SizedBox(height: 15),

                  balanceSection(),

                  const SizedBox(height: 50),

                  searchSection(),

                  // Food categories
                  // Food products
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
