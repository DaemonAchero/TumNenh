
import 'package:flutter/material.dart';

Future<void> showWalletBottomSheet(BuildContext context) async {
  final TextEditingController amountController =
  TextEditingController(text: '2.19');

  final amount = await showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black54,

    builder: (sheetContext) {
      return Container(
        height: 390,
        width: double.infinity,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(32),
            topRight: Radius.circular(32),
          ),
        ),

        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22),

            child: Column(
              children: [

                const SizedBox(height: 8),

                // Small drag indicator
                Container(
                  width: 55,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.black26,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),

                const SizedBox(height: 55),

                // TITLE
                const Text(
                  'Wallet',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w500,
                  ),
                ),

                const SizedBox(height: 25),

                // DESCRIPTION
                const Text(
                  'Please enter the amount you want to\ntop up',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.black87,
                  ),
                ),

                const SizedBox(height: 45),

                // AMOUNT INPUT
                TextField(
                  controller: amountController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 27,
                    fontWeight: FontWeight.w500,
                  ),
                  decoration: const InputDecoration(
                    prefixText: '\$',
                    prefixStyle: TextStyle(
                      fontSize: 27,
                      color: Colors.black87,
                    ),
                    border: InputBorder.none,
                    hintText: '0.00',
                  ),
                ),

                const Divider(
                  thickness: 1,
                  color: Color(0xFFD0D0D0),
                ),

                const Spacer(),

                // ENTER BUTTON
                SizedBox(
                  width: double.infinity,
                  height: 30,
                  child: ElevatedButton(
                    onPressed: () {
                      final enteredAmount = amountController.text.trim();

                      Navigator.pop(sheetContext, enteredAmount);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF333333),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(7),
                      ),
                    ),
                    child: const Text(
                      'Enter',
                      style: TextStyle(fontSize: 14),
                    ),
                  ),
                ),

                const SizedBox(height: 25),
              ],
            ),
          ),
        ),
      );
    },
  );

  amountController.dispose();

  if (amount != null) {
    debugPrint('Top up amount: \$$amount');
  }
}
//I hate this one the most Fuck this pop up