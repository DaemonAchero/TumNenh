
import 'package:flutter/material.dart';
import 'package:mobile/Section-4/reuseable-widget/wallet_bottom_sheet.dart';

class balanceSection extends StatefulWidget {
  const balanceSection({super.key});

  @override
  State<balanceSection> createState() => _balanceSectionState();
}

class _balanceSectionState extends State<balanceSection> {

  // Store the current balance
  double balance = 0.00;

  // Open wallet and receive the entered amount
  Future<void> topUp() async {
    final amount = await showWalletBottomSheet(context);

    // User closed the popup without entering an amount
    if (!mounted || amount == null) return;

    // Convert String into double
    final double? topUpAmount = double.tryParse(amount);

    // Check whether the amount is valid
    if (topUpAmount == null || topUpAmount <= 0) {
      return;
    }

    // Add the top-up amount to the current balance
    setState(() {
      balance += topUpAmount;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [

          // LEFT SIDE BALANCE
          Expanded(
            flex: 4,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Balance",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                  ),
                ),

                const SizedBox(height: 8),

                Row(
                  children: [
                    Text(
                      '\$${balance.toStringAsFixed(2)}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 30,
                        fontWeight: FontWeight.w300,
                      ),
                    ),

                    const SizedBox(width: 5),

                    const Icon(
                      Icons.keyboard_arrow_down,
                      color: Colors.white,
                      size: 15,
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // TOP UP BUTTON
                GestureDetector(
                  onTap: topUp,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(5),
                      border: Border.all(color: Colors.white54),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Top up',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontFamily: 'AppleFonts',
                          ),
                        ),

                        const SizedBox(width: 4),

                        const Icon(
                          Icons.north_east,
                          color: Colors.white,
                          size: 12,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 10),

          // RIGHT SIDE ACTION BUTTONS
          Expanded(
            flex: 6,
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: actionButton(
                        Icons.favorite_border,
                        'Favorite',
                      ),
                    ),

                    const SizedBox(width: 5),

                    Expanded(
                      child: actionButton(
                        Icons.receipt_long_outlined,
                        'Status',
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 5),

                actionButton(
                  Icons.shopping_cart_outlined,
                  'Cart',
                  fullWidth: true,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget actionButton(
      IconData icon,
      String title, {
        bool fullWidth = false,
      }) {
    return Container(
      height: 50,
      width: fullWidth ? double.infinity : null,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.35),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white54),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 16,
            color: Colors.black87,
          ),

          const SizedBox(width: 6),

          Text(
            title,
            style: const TextStyle(
              fontSize: 11,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}
