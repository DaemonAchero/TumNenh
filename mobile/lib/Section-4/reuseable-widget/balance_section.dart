import 'package:flutter/material.dart';
import 'package:mobile/Section-4/reuseable-widget/wallet_bottom_sheet.dart';

class balanceSection extends StatelessWidget {
  const balanceSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          //Left Side Balance
          Expanded(
            flex: 4,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Balance",
                  style: TextStyle(color: Colors.white, fontSize: 12,),
                ),
                SizedBox(height: 8),
                Row(
                  children: [
                    Text(
                      '\$0.00',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 30,
                        fontWeight: FontWeight.w300,
                      ),
                    ),
                    SizedBox(width: 5),
                    Icon(
                      Icons.keyboard_arrow_down,
                      color: Colors.white,
                      size: 15,
                    ),
                  ],
                ),
                SizedBox(height: 12),
                //Top up button
                /*Container(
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
                      Text(
                        'Top up',
                        style: TextStyle(color: Colors.white, fontSize: 10, fontFamily: 'AppleFonts',),
                      ),
                      SizedBox(width: 4),
                      Icon(Icons.north_east, color: Colors.white, size: 12),
                    ],
                  ),
                ),*/
                GestureDetector(
                  onTap: () {
                    showWalletBottomSheet(context);
                  },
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
                        Text(
                          'Top up',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontFamily: 'AppleFonts',
                          ),
                        ),
                        SizedBox(width: 4),
                        Icon(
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
          SizedBox(width: 10),
          //Right side Action button
          Expanded(
            flex: 6,
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: actionButton(Icons.favorite_border, 'Favorite'),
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

  Widget actionButton(IconData icon, String title, {bool fullWidth = false}) {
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
          Icon(icon, size: 16, color: Colors.black87),
          const SizedBox(width: 6),
          Text(
            title,
            style: const TextStyle(fontSize: 11, color: Colors.black87),
          ),
        ],
      ),
    );
  }
}
