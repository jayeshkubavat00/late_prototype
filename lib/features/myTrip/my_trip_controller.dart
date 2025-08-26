import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

class MyTripsController extends GetxController {
  var isLoading = false.obs;
  var trips = <DocumentSnapshot>[].obs;

  final _firestore = FirebaseFirestore.instance;

  @override
  void onInit() {
    super.onInit();
    fetchTrips();
  }

  Future<void> fetchTrips() async {
    try {
      isLoading.value = true;
      final userId = FirebaseAuth.instance.currentUser!.uid;

      final snapshot = await _firestore
          .collection("trips")
          .where("creatorId", isEqualTo: userId)
          .get();

      trips.value = snapshot.docs;
    } catch (e) {
      print("Error fetching trips: $e");
    } finally {
      isLoading.value = false;
    }
  }

  /// Approve a booking
  Future<void> approveBooking(String tripId, String bookingEmail) async {
    try {
      isLoading.value = true;

      final tripRef = _firestore.collection("trips").doc(tripId);
      final tripSnap = await tripRef.get();

      if (!tripSnap.exists) return;

      int seatsAvailable = tripSnap['seatsAvailable'] ?? 0;
      List bookings = tripSnap['bookings'] ?? [];

      // Find the booking
      final bookingIndex = bookings.indexWhere((b) =>
          b['email'] == bookingEmail && b['request_status'] == "Pending");

      if (bookingIndex == -1) return;

      bookings[bookingIndex]['request_status'] = "Approved";
      await tripRef
          .update({'bookings': bookings, 'seatsAvailable': seatsAvailable});
      fetchTrips();
    } catch (e) {
      print("Error approving booking: $e");
    } finally {
      isLoading.value = false;
      update();
    }
  }

  /// Reject a booking
  Future<void> rejectBooking(String tripId, String bookingEmail) async {
    try {
      isLoading.value = true;
      update();
      final tripRef = _firestore.collection("trips").doc(tripId);
      final tripSnap = await tripRef.get();

      if (!tripSnap.exists) return;

      int seatsAvailable = tripSnap['seatsAvailable'] ?? 0;
      List bookings = tripSnap['bookings'] ?? [];

      // Find the booking
      final bookingIndex = bookings.indexWhere((b) =>
          b['email'] == bookingEmail && b['request_status'] != "Rejected");

      if (bookingIndex == -1) return;

      // If previously accepted, free up the seats
      if (bookings[bookingIndex]['request_status'] == "Accepted") {
        seatsAvailable += int.tryParse(bookings[bookingIndex]['seats']) ?? 1;
      }

      bookings[bookingIndex]['request_status'] = "Rejected";

      await tripRef
          .update({'bookings': bookings, 'seatsAvailable': seatsAvailable});
      fetchTrips();
    } catch (e) {
      print("Error rejecting booking: $e");
    } finally {
      isLoading.value = false;
      update();
    }
  }
}
