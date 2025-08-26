import 'dart:developer';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:inter_city_mob/features/home/models/ride_model.dart';

class MyBookingsController extends GetxController {
  var isLoading = false.obs;
  var bookings = <RideModel>[].obs;

  final _firestore = FirebaseFirestore.instance;

  @override
  void onInit() {
    super.onInit();
    fetchMyBookings();
  }

  Future<void> fetchMyBookings() async {
    try {
      isLoading.value = true;
      final userId = FirebaseAuth.instance.currentUser!.uid;

      final snapshot = await _firestore.collection("trips").get();

      final List<RideModel> myBookingList = [];

      for (var doc in snapshot.docs) {
        final data = doc.data();

        if (data.containsKey('bookings')) {
          // bookings is a list of maps
          final bookingsList =
              List<Map<String, dynamic>>.from(data['bookings']);

          // Find booking for current user
          final userBooking = bookingsList.firstWhere(
            (booking) => booking['bookerId'] == userId,
            orElse: () => {},
          );

          if (userBooking.isNotEmpty) {
            // Map user's booking status into the RideModel
            RideModel ride = RideModel.fromFirestore(doc);
            ride.status = userBooking['status'] ?? 'Pending';
            ride.seats = userBooking['seats'] ?? 1;
            myBookingList.add(ride);
          }
        }
      }

      log("My bookings count: ${myBookingList.length}");
      bookings.value = myBookingList;
    } catch (e) {
      log("Error fetching my bookings: $e");
    } finally {
      isLoading.value = false;
    }
  }
}
