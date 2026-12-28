import 'package:flutter/material.dart';

Future<String?> showWalletBottomSheet(BuildContext context) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black54,
    builder: (sheetContext) {
      return const WalletBottomSheet();
    },
  );
}

class WalletBottomSheet extends StatefulWidget {
  const WalletBottomSheet({super.key});

  @override
  State<WalletBottomSheet> createState() => _WalletBottomSheetState();
}

class _WalletBottomSheetState extends State<WalletBottomSheet> {
  late final TextEditingController amountController;

  bool showPaymentMethods = false;

  @override
  void initState() {
    super.initState();
    amountController = TextEditingController(text: '2.19');
  }

  @override
  void dispose() {
    amountController.dispose();
    super.dispose();
  }

  void goToPaymentMethods() {
    final amount = amountController.text.trim();
    final parsedAmount = double.tryParse(amount);

    if (parsedAmount == null || parsedAmount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid amount')),
      );
      return;
    }

    setState(() {
      showPaymentMethods = true;
    });
  }

  void selectPaymentMethod(String method) {
    final amount = amountController.text.trim();

    // Return the amount to balanceSection
    Navigator.of(context).pop(amount);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Container(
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
              child: showPaymentMethods
                  ? paymentMethodPage()
                  : amountPage(),
            ),
          ),
        ),
      ),
    );
  }

  Widget amountPage() {
    return Column(
      children: [
        const SizedBox(height: 8),
        dragIndicator(),
        const SizedBox(height: 55),

        const Text(
          'Wallet',
          style: TextStyle(fontSize: 26, fontWeight: FontWeight.w500),
        ),

        const SizedBox(height: 25),

        const Text(
          'Please enter the amount you want to\ntop up',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13),
        ),

        const SizedBox(height: 45),

        TextField(
          controller: amountController,
          keyboardType: const TextInputType.numberWithOptions(
            decimal: true,
          ),
          textInputAction: TextInputAction.done,
          onSubmitted: (value) => goToPaymentMethods(),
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

        const Divider(thickness: 1),

        const SizedBox(height: 20),

        SizedBox(
          width: double.infinity,
          height: 30,
          child: ElevatedButton(
            onPressed: goToPaymentMethods,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF333333),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(7),
              ),
            ),
            child: const Text('Enter'),
          ),
        ),

        const SizedBox(height: 25),
      ],
    );
  }

  Widget paymentMethodPage() {
    return Column(
      children: [
        const SizedBox(height: 8),
        dragIndicator(),
        const SizedBox(height: 35),

        const Text(
          'Payment Method',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w500),
        ),

        const SizedBox(height: 25),

        const Text(
          'Please select your payment method to top\nup the amount',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12, color: Colors.black54),
        ),

        const SizedBox(height: 35),

        // ABA button
        SizedBox(
          width: double.infinity,
          height: 45,
          child: ElevatedButton(
            onPressed: () => selectPaymentMethod('ABA'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF155B80),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(5),
              ),
            ),
            child: const Text('ABA'),
          ),
        ),

        const SizedBox(height: 12),

        // ACLEDA button
        SizedBox(
          width: double.infinity,
          height: 45,
          child: OutlinedButton(
            onPressed: () => selectPaymentMethod('ACLEDA'),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFF155B80),
              side: const BorderSide(color: Colors.black54),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(5),
              ),
            ),
            child: const Text('🌐  ACLEDA'),
          ),
        ),

        const SizedBox(height: 20),

        TextButton(
          onPressed: () {
            setState(() {
              showPaymentMethods = false;
            });
          },
          child: const Text('Back'),
        ),

        const SizedBox(height: 10),
      ],
    );
  }

  Widget dragIndicator() {
    return Container(
      width: 55,
      height: 4,
      decoration: BoxDecoration(
        color: Colors.black26,
        borderRadius: BorderRadius.circular(10),
      ),
    );
  }
}
