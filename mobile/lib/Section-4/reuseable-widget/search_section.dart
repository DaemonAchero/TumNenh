
import 'package:flutter/material.dart';

// SEARCH BAR
class SearchBarWidget extends StatelessWidget {
  const SearchBarWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        height: 45,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            const Icon(
              Icons.search,
              color: Colors.black87,
              size: 18,
            ),

            const SizedBox(width: 12),

            Expanded(
              child: TextField(
                decoration: const InputDecoration(
                  hintText:
                  'What are you craving? (eg. shop name, food name)',
                  hintStyle: TextStyle(
                    color: Colors.black38,
                    fontSize: 10,
                  ),
                  border: InputBorder.none,
                  isCollapsed: true,
                ),
                style: const TextStyle(fontSize: 12),
              ),
            ),

            const Icon(
              Icons.filter_list,
              color: Colors.black87,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }
}

// CATEGORY TABS
class CategoryTabs extends StatefulWidget {
  const CategoryTabs({super.key});

  @override
  State<CategoryTabs> createState() => _CategoryTabsState();
}

class _CategoryTabsState extends State<CategoryTabs> {
  int selectedCategory = 0;

  final List<String> categories = [
    'All Food',
    'Khmer Food',
    'Chinese Food',
    'Burger',
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: List.generate(
            categories.length,
                (index) {
              bool isSelected = selectedCategory == index;

              return GestureDetector(
                onTap: () {
                  setState(() {
                    selectedCategory = index;
                  });
                },
                child: Container(
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    gradient: isSelected
                        ? const LinearGradient(
                      colors: [
                        Color(0xFFB5F45B),
                        Color(0xFF72D719),
                      ],
                    )
                        : null,
                  ),
                  child: Text(
                    categories[index],
                    style: TextStyle(
                      fontSize: 10,
                      color: Colors.black,
                      fontWeight: isSelected
                          ? FontWeight.w600
                          : FontWeight.normal,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
