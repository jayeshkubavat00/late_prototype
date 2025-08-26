import 'dart:async';
import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:inter_city_mob/features/myTrip/my_trip_controller.dart';
import '../home/models/ride_model.dart';
import '../location/location_controller.dart';

class StartTripController extends GetxController {
  final String tripId; // Trip ID passed from previous screen
  StartTripController({required this.tripId});

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final DatabaseReference _db = FirebaseDatabase.instance.ref();

  RxBool isExpanded = false.obs;
  RxBool isLoading = false.obs;
  RxBool hasTrip = false.obs;
  Rxn<RideModel> ongoingTrip = Rxn<RideModel>();
  var markers = <Marker>{}.obs;
  var polylines = <Polyline>{}.obs;
  var polylinePoints = <LatLng>[].obs;

  GoogleMapController? mapController;
  StreamSubscription<Position?>? _positionStream;

  LocationController locationController = Get.put(LocationController());

  // OSRM API
  final String osrmApiUrl = "http://router.project-osrm.org/route/v1/driving";

  @override
  void onInit() {
    super.onInit();
    locationController.checkPermissionsAndStart();
    fetchTripById();
  }

  @override
  void onClose() {
    stopLiveLocation();
    super.onClose();
  }

  // Toggle trip info expansion
  void toggleExpanded() => isExpanded.value = !isExpanded.value;

  /// Fetch specific trip by tripId
  Future<void> fetchTripById() async {
    try {
      isLoading.value = true;

      final doc = await _firestore.collection("trips").doc(tripId).get();

      if (!doc.exists) {
        hasTrip.value = false;
        ongoingTrip.value = null;
        return;
      }

      final trip = RideModel.fromFirestore(doc);
      ongoingTrip.value = trip;
      hasTrip.value = true;

      if (trip.status == "started" || trip.status == "ongoing") {
        await _setupMapData();
        _startLiveLocationStreaming();
      }
    } catch (e) {
      debugPrint("Error fetching trip: $e");
      hasTrip.value = false;
      ongoingTrip.value = null;
    } finally {
      isLoading.value = false;
    }
  }

  /// Setup markers and polylines
  Future<void> _setupMapData() async {
    final trip = ongoingTrip.value;
    if (trip == null) return;

    markers.clear();
    polylines.clear();
    polylinePoints.clear();

    // Start and End markers
    markers.add(
      Marker(
        markerId: const MarkerId('start'),
        position: LatLng(trip.fromLat, trip.fromLong),
        infoWindow: InfoWindow(title: 'Start: ${trip.from}'),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
      ),
    );

    markers.add(
      Marker(
        markerId: const MarkerId('end'),
        position: LatLng(trip.toLat, trip.toLong),
        infoWindow: InfoWindow(title: 'End: ${trip.to}'),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
      ),
    );

    // Customer markers
    for (int i = 0; i < trip.bookings.length; i++) {
      final b = trip.bookings[i];
      markers.add(
        Marker(
          markerId: MarkerId('customer_$i'),
          position: LatLng(b.pickupLat, b.pickupLon),
          infoWindow: InfoWindow(title: b.name, snippet: 'Seats: ${b.seats}'),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
        ),
      );
    }

    await _getPolyline();
  }

  /// Fetch polyline from OSRM API
  Future<void> _getPolyline() async {
    final trip = ongoingTrip.value;
    if (trip == null) return;

    List<String> coords = ['${trip.fromLong},${trip.fromLat}'];
    for (var b in trip.bookings) coords.add('${b.pickupLon},${b.pickupLat}');
    coords.add('${trip.toLong},${trip.toLat}');
    final url =
        '$osrmApiUrl/${coords.join(';')}?geometries=geojson&overview=full';

    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['routes'] != null && data['routes'].isNotEmpty) {
          final geometry = data['routes'][0]['geometry'];
          polylinePoints.value = (geometry['coordinates'] as List)
              .map((c) =>
                  LatLng((c[1] as num).toDouble(), (c[0] as num).toDouble()))
              .toList();

          polylines.add(Polyline(
            polylineId: const PolylineId('trip_route'),
            points: polylinePoints,
            color: Colors.blue,
            width: 5,
          ));
        }
      } else {
        _createFallbackPolyline();
      }
    } catch (e) {
      debugPrint("Error fetching polyline: $e");
      _createFallbackPolyline();
    }
  }

  void _createFallbackPolyline() {
    final trip = ongoingTrip.value;
    if (trip == null) return;

    List<LatLng> points = [LatLng(trip.fromLat, trip.fromLong)];
    for (var b in trip.bookings) points.add(LatLng(b.pickupLat, b.pickupLon));
    points.add(LatLng(trip.toLat, trip.toLong));

    polylinePoints.value = points;
    polylines.add(Polyline(
      polylineId: const PolylineId('trip_route'),
      points: polylinePoints,
      color: Colors.blue,
      width: 5,
    ));
  }

  /// Start the trip
  Future<void> startTrip() async {
    final trip = ongoingTrip.value;
    if (trip == null) return;

    try {
      isLoading.value = true;

      // Update trip status in Firestore
      await _firestore
          .collection("trips")
          .doc(tripId)
          .update({"status": "started"});
      ongoingTrip.value = trip..status = "started";

      // Clear old polyline points
      polylinePoints.clear();

      // Start location streaming
      _startLiveLocationStreaming();

      Get.snackbar("Trip Started", "Live location sharing started!");
    } catch (e) {
      debugPrint("Error starting trip: $e");
    } finally {
      isLoading.value = false;
    }
  }

  /// End the trip
  /// End the trip
  Future<void> endTrip() async {
    final trip = ongoingTrip.value;
    if (trip == null) return;

    try {
      isLoading.value = true;

      // Update status in Firestore to "endtrip"
      await _firestore
          .collection("trips")
          .doc(tripId)
          .update({"status": "trip-end"});
      ongoingTrip.value = trip..status = "trip-end";

      // Remove live location from Realtime DB
      await _db.child('liveTrips/$tripId/driver').remove();

      stopLiveLocation();
      Get.back();

      Get.snackbar("Trip Ended", "Live location sharing stopped!");
    } catch (e) {
      debugPrint("Error ending trip: $e");
    } finally {
      isLoading.value = false;
      Get.find<MyTripsController>().fetchTrips();
    }
  }

  /// Live location streaming
  void _startLiveLocationStreaming() {
    final trip = ongoingTrip.value;
    if (trip == null) return;

    _positionStream = locationController.currentPosition.stream.listen((pos) {
      if (pos == null) return;

      _db.child('liveTrips/$tripId/driver').set({
        'lat': pos.latitude,
        'lng': pos.longitude,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      });

      _updateDriverMarker(pos);
    });
  }

  void _updateDriverMarker(Position position) {
    final driverLatLng = LatLng(position.latitude, position.longitude);

    // Remove old driver marker
    markers.removeWhere((m) => m.markerId.value == 'driver');

    // Add driver marker with asset if needed
    // markers.add(Marker(
    //   markerId: const MarkerId('driver'),
    //   position: driverLatLng,
    //   infoWindow: const InfoWindow(title: 'Driver Location'),
    //   icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange),
    // ));

    // Animate camera
    mapController?.animateCamera(CameraUpdate.newLatLng(driverLatLng));

    // Add to polyline for live route
    // polylinePoints.add(driverLatLng);

    polylines.clear();
    polylines.add(Polyline(
      polylineId: const PolylineId('live_trip_polyline'),
      points: List.from(polylinePoints),
      color: Colors.blue,
      width: 5,
    ));
  }

  void stopLiveLocation() {
    _positionStream?.cancel();
    locationController.toggleStreaming();
  }

  void setMapController(GoogleMapController controller) {
    mapController = controller;
  }

  Future<void> fitMarkersInCamera() async {
    if (mapController == null || markers.isEmpty) return;

    double minLat = markers.first.position.latitude;
    double maxLat = markers.first.position.latitude;
    double minLng = markers.first.position.longitude;
    double maxLng = markers.first.position.longitude;

    for (var m in markers) {
      minLat = m.position.latitude < minLat ? m.position.latitude : minLat;
      maxLat = m.position.latitude > maxLat ? m.position.latitude : maxLat;
      minLng = m.position.longitude < minLng ? m.position.longitude : minLng;
      maxLng = m.position.longitude > maxLng ? m.position.longitude : maxLng;
    }

    await mapController!.animateCamera(CameraUpdate.newLatLngBounds(
      LatLngBounds(
          southwest: LatLng(minLat, minLng), northeast: LatLng(maxLat, maxLng)),
      100,
    ));
  }
}
