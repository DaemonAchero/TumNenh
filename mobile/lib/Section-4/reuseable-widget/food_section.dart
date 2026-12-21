
import 'package:flutter/material.dart';
import 'product_card.dart';

class FoodProduct {
  final String name;
  final String image;
  final String oldPrice;
  final String price;

  const FoodProduct({
    required this.name,
    required this.image,
    required this.oldPrice,
    required this.price,
  });
}

class FoodSection extends StatelessWidget {
  final String title;
  final List<FoodProduct> products;

  const FoodSection({
    super.key,
    required this.title,
    required this.products,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        // Section Heading
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),

            GestureDetector(
              onTap: () {
                // See More action
              },
              child: const Row(
                children: [
                  Text(
                    'See More',
                    style: TextStyle(
                      color: Color(0xFF168B24),
                      fontSize: 10,
                    ),
                  ),
                  SizedBox(width: 3),
                  Icon(
                    Icons.chevron_right,
                    color: Color(0xFF168B24),
                    size: 15,
                  ),
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        // Product Grid
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: products.length,
          gridDelegate:
          const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 15,
            childAspectRatio: 0.95,
          ),
          itemBuilder: (context, index) {
            final product = products[index];

            return ProductCard(
              name: product.name,
              image: product.image,
              oldPrice: product.oldPrice,
              price: product.price,
            );
          },
        ),
      ],
    );
  }
}
