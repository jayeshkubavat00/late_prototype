import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import '../../home/models/ride_model.dart';
import '../../location/location_controller.dart';

class StartTripController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final DatabaseReference _db = FirebaseDatabase.instance.ref();

  var isLoading = false.obs;
  var hasTrip = false.obs;
  var ongoingTrip = Rxn<RideModel>();

  LocationController locationController = Get.put(LocationController());
  StreamSubscription<Position?>? _positionStream;

  @override
  void onInit() {
    super.onInit();
    locationController
        .checkPermissionsAndStart(); // Start getting current location
    fetchOngoingTrip();
  }

  /// Fetch ongoing trip for the driver
  Future<void> fetchOngoingTrip() async {
    try {
      isLoading.value = true;
      final userId = FirebaseAuth.instance.currentUser!.uid;

      final snapshot = await _firestore
          .collection("trips")
          .where("creatorId", isEqualTo: userId)
          .get();

      if (snapshot.docs.isEmpty) {
        hasTrip.value = false;
        ongoingTrip.value = null;
        return;
      }

      hasTrip.value = true;

      final ongoingDocs =
          snapshot.docs.where((doc) => doc['status'] == "ongoing");

      if (ongoingDocs.isNotEmpty) {
        ongoingTrip.value = RideModel.fromFirestore(ongoingDocs.first);
      } else {
        ongoingTrip.value = null;
      }
    } catch (e) {
      print("Error fetching trips: $e");
      hasTrip.value = false;
      ongoingTrip.value = null;
    } finally {
      isLoading.value = false;
    }
  }

  /// Start the trip
  Future<void> startTrip() async {
    if (ongoingTrip.value == null) return;

    try {
      isLoading.value = true;

      // Update Firestore status
      await _firestore
          .collection("trips")
          .doc(ongoingTrip.value!.tripId)
          .update({"status": "started"});

      ongoingTrip.value!.status = "started";

      // Start live location streaming
      _startLiveLocationStreaming();

      Get.snackbar("Trip Started", "Live location sharing started!");
    } catch (e) {
      print("Error starting trip: $e");
    } finally {
      isLoading.value = false;
    }
  }

  /// Send driver's live location to Firebase RTDB
  void _startLiveLocationStreaming() {
    if (ongoingTrip.value == null) return;

    _positionStream = locationController.currentPosition.stream.listen((pos) {
      if (pos == null) return;
      _db.child('liveTrips/${ongoingTrip.value!.tripId}').set({
        'driverId': ongoingTrip.value!.creatorId,
        'lat': pos.latitude,
        'lng': pos.longitude,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      });
    });
  }

  /// Stop live location updates
  void stopLiveLocation() {
    _positionStream?.cancel();
    locationController.toggleStreaming(); // optional: stop location updates
  }

  /// Passenger can listen to live location
  Stream<Map<String, dynamic>> listenLiveLocation() {
    if (ongoingTrip.value == null) return const Stream.empty();
    return _db.child('liveTrips/${ongoingTrip.value!.tripId}').onValue.map(
          (event) => Map<String, dynamic>.from(
            event.snapshot.value as Map<dynamic, dynamic>? ?? {},
          ),
        );
  }
}
