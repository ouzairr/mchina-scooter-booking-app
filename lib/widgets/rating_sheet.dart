import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../api_service.dart';

/// Bottom sheet shown after a ride ends: lets the rider give 1-5 stars
/// and sends the rating to the backend.
void showRatingSheet(
  BuildContext context, {
  required String? rideId,
  required String scooter,
  required String duration,
  required double cost,
}) {
  int selectedRating = 0;

  showModalBottomSheet(
    context: context,
    isDismissible: false,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
    ),
    builder: (context) => StatefulBuilder(
      builder: (context, setModalState) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(width: 45, height: 5, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10))),
              const SizedBox(height: 20),
              const Icon(Icons.electric_scooter, size: 60, color: Colors.orange),
              const SizedBox(height: 12),
              const Text("How was your ride?", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(scooter, style: const TextStyle(color: Colors.grey)),
              const SizedBox(height: 20),

              // Star rating
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (index) {
                  return GestureDetector(
                    onTap: () => setModalState(() => selectedRating = index + 1),
                    child: Icon(
                      index < selectedRating ? Icons.star : Icons.star_border,
                      color: Colors.yellow[700],
                      size: 45,
                    ),
                  );
                }),
              ),
              const SizedBox(height: 8),
              Text(
                selectedRating == 0 ? "Tap to rate" :
                selectedRating == 1 ? "😞 Poor" :
                selectedRating == 2 ? "😐 Fair" :
                selectedRating == 3 ? "🙂 Good" :
                selectedRating == 4 ? "😊 Great" : "🤩 Excellent!",
                style: TextStyle(
                  color: selectedRating == 0 ? Colors.grey : Colors.yellow[800],
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 24),

              // Ride summary mini
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _summaryItem(Icons.timer, duration, "Duration"),
                    _summaryItem(Icons.attach_money, "${cost.toStringAsFixed(2)} DH", "Cost"),
                    _summaryItem(Icons.electric_scooter, scooter.replaceAll('MCHINA_', ''), "Scooter"),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: () async {
                    // Save rating to backend
                    if (selectedRating > 0 && rideId != null) {
                      try {
                        final token = await ApiService.getToken();
                        await http.patch(
                          Uri.parse('${ApiService.baseUrl}/rides/$rideId/rating'),
                          headers: {
                            'Content-Type': 'application/json',
                            'Authorization': 'Bearer $token',
                          },
                          body: jsonEncode({'rating': selectedRating}),
                        );
                      } catch (e) {
                        debugPrint('Error saving rating: $e');
                      }
                    }
                    if (!context.mounted) return;
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.yellow[700],
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  ),
                  child: Text(
                    selectedRating == 0 ? "SKIP" : "SUBMIT RATING",
                    style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],
          ),
        );
      },
    ),
  );
}

Widget _summaryItem(IconData icon, String value, String label) {
  return Column(
    children: [
      Icon(icon, color: Colors.orange, size: 22),
      const SizedBox(height: 4),
      Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
      Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
    ],
  );
}
