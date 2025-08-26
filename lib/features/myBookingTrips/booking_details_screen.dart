import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:inter_city_mob/features/home/models/ride_model.dart';
import 'customer_live_tracking_screen.dart';
import 'customer_live_tracking_binding.dart';

// Example usage in your booking or trip details screen
class BookingDetailsScreen extends StatelessWidget {
  final RideModel data;
  const BookingDetailsScreen({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Booking'),
      ),
      body: Column(
        children: [
          // Your booking details here
          const Expanded(
            child: Center(
              child: Text('Booking Details'),
            ),
          ),

          // Track Live Location Button
          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  // Navigate to customer live tracking screen
                  // Pass the RideModel as argument
                  Get.to(
                    () => const CustomerLiveTrackingScreen(),
                    binding: CustomerLiveTrackingBinding(),
                    arguments: {
                      'trip': data, // Pass your RideModel here
                    },
                  );
                },
                icon: const Icon(Icons.location_on),
                label: const Text('Track Driver Live'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Alternative: Create a method to handle navigation
class NavigationHelper {
  static void navigateToLiveTracking(RideModel trip) {
    Get.to(
      () => const CustomerLiveTrackingScreen(),
      binding: CustomerLiveTrackingBinding(),
      arguments: {
        'trip': trip,
      },
    );
  }
}

// Example of how to use in your booking list
class BookingCard extends StatelessWidget {
  final RideModel trip;

  const BookingCard({super.key, required this.trip});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${trip.from} → ${trip.to}',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text('Status: ${trip.status}'),
            const SizedBox(height: 12),

            // Show track button only if trip is started
            if (trip.status == 'started')
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () =>
                      NavigationHelper.navigateToLiveTracking(trip),
                  icon: const Icon(Icons.location_on, size: 18),
                  label: const Text('Track Live'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                ),
              )
            else
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  trip.status == 'ongoing'
                      ? 'Waiting for driver to start'
                      : 'Trip not started yet',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.grey.shade600,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
