
import 'package:flutter/material.dart';
import 'package:mobile/Section-4/reuseable-widget/balance_section.dart';
import 'package:mobile/Section-4/reuseable-widget/food_section.dart';
import 'package:mobile/Section-4/reuseable-widget/food_data.dart';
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

          // 2. Main page content
          SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                children: [
                  const SizedBox(height: 30),

                  profileCard(),

                  const SizedBox(height: 15),

                  balanceSection(),

                  const SizedBox(height: 25),

                  // 3. White background and search bar
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      // WHITE BACKGROUND
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(top: 22),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(40),
                            topRight: Radius.circular(40),
                          ),
                        ),

                        child: Column(
                          children: [
                            // Space for floating search bar
                            const SizedBox(height: 65),

                            // CATEGORY TABS
                            const CategoryTabs(),

                            const SizedBox(height: 30),

                            // BEST SELL DISHES
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                              ),
                              child: FoodSection(
                                title: 'Best Sell Dishes',
                                products: bestSellProducts,
                              ),
                            ),

                            const SizedBox(height: 30),

                            // MOST DISCOUNT
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                              ),
                              child: FoodSection(
                                title: 'Most Discount',
                                products: discountProducts,
                              ),
                            ),

                            const SizedBox(height: 40),
                          ],
                        ),
                      ),

                      // FLOATING SEARCH BAR
                      const Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        child: SearchBarWidget(),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
