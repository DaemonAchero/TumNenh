
import 'package:flutter/material.dart';

class profileCard extends StatelessWidget {
  const profileCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 60,
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(19),
        gradient: LinearGradient(
          colors: [
            Colors.white.withOpacity(0.35),
            Colors.white.withOpacity(0.15),
          ],
        ),
        border: Border.all(
          color: Colors.white.withOpacity(0.8),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),

      child: Row(
        children: [
          // Profile Picture image
          CircleAvatar(
            radius: 22,
            backgroundImage: const AssetImage(
              'lib/assets/images/placeholder',
            ),
          ),

          const SizedBox(width: 10),

          // Name and Customer Status
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text(
                      'Im Boravath',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                    ),

                    SizedBox(width: 5),

                    Icon(
                      Icons.verified,
                      color: Color(0xFF168B24),
                      size: 15,
                    ),
                  ],
                ),

                const SizedBox(height: 3),

                const Text(
                  '• Customer',
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.black54,
                  ),
                ),
              ],
            ),
          ),

          // Right Action Button
          Container(
            height: 30,
            width: 30,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.shopping_bag,
              color: Color(0xFF69C900),
              size: 18,
            ),
          ),

          const SizedBox(width: 4),
        ],
      ),
    );
  }
}
