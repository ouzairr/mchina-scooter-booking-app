import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../api_service.dart';
import '../utils/card_formatters.dart';

/// Bottom sheet for entering a card. [onCardAdded] lets the map screen
/// update its own state (it used to call setState here directly).
void showAddPaymentSheet(BuildContext context, {required VoidCallback onCardAdded}) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
    ),
    builder: (context) => Padding(
      padding: EdgeInsets.only(
        // This is crucial: it pushes the sheet up when the keyboard appears
        bottom: MediaQuery.of(context).viewInsets.bottom + 20, 
        left: 24, right: 24, top: 20
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(child: Container(width: 45, height: 5, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10)))),
          const SizedBox(height: 25),
          const Text("Add Payment Method", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          
          _paymentField(label: "Card Number", hint: "0000 0000 0000 0000", icon: Icons.credit_card, maxLength: 19,additionalFormatters: [CardNumberFormatter()],),
          const SizedBox(height: 15),
          
          Row(
            children: [
              Expanded(child: _paymentField(label: "Expiry", hint: "MM/YY", maxLength: 5, additionalFormatters: [CardExpirationFormatter()],)),
              const SizedBox(width: 19),
              Expanded(child: _paymentField(label: "CVV", hint: "123", isPassword: true, maxLength: 3, )),
            ],
          ),
          
          const SizedBox(height: 30),
          SizedBox(
            width: double.infinity,
            height: 55,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2D3134),
                minimumSize: const Size(double.infinity, 50),
               shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
  
              ),
              onPressed: () async {
  // Extract last4 from card number field
  // For now we'll use a simple approach
  onCardAdded();
  // Grab these before the await: after Navigator.pop the sheet's context is gone.
  final navigator = Navigator.of(context);
  final messenger = ScaffoldMessenger.of(context);

  try {
    await ApiService.addPayment('4242', 'visa'); // Replace with actual last4
    navigator.pop();
    messenger.showSnackBar(
      const SnackBar(
        content: Text("Payment method added successfully!"),
        backgroundColor: Colors.green,
      ),
    );
  } catch (e) {
    debugPrint('Error saving card: $e');
  }
},
              
              child: const Text("Save Card", style: TextStyle(color: Colors.white)),
            ),
          ),
        ],
      ),
    ),
  );
}

// Helper for clean fields
Widget _paymentField({
  required String label, 
  required String hint, 
  IconData? icon, 
  bool isPassword = false,
  int? maxLength,
  List<TextInputFormatter>? additionalFormatters,
  }) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.w600)),
      TextField(
        obscureText: isPassword,
        keyboardType: TextInputType.number,
        maxLength: maxLength,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly, // Only allows 0-9
          ...?additionalFormatters,
        ],
        decoration: InputDecoration(
          counterText: "",
          hintText: hint,
          prefixIcon: icon != null ? Icon(icon, color: Colors.orange) : null,
          enabledBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Colors.black12)),
          focusedBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Color(0xFFFFB74D))),
        ),
      ),
    ],
  );
}
