import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:firebase_database/firebase_database.dart';
import '../../core/constants/app_spacing.dart';
import '../../shared/theme/app_assets.dart';
import '../../shared/theme/app_text_styles.dart';
import '../home/models/ride_model.dart';

class CustomerLiveTrackingController extends GetxController {
  final DatabaseReference _db = FirebaseDatabase.instance.ref();
  final String osrmApiUrl = "http://router.project-osrm.org/route/v1/driving";

  RxBool isLoading = false.obs;
  Rx<RideModel?> trip = Rxn<RideModel>();
  Rx<Map<String, dynamic>?> driverLocation = Rxn<Map<String, dynamic>>();
  RxSet<Marker> markers = <Marker>{}.obs;
  RxSet<Polyline> polylines = <Polyline>{}.obs;
  RxList<LatLng> polylinePoints = <LatLng>[].obs;

  GoogleMapController? mapController;
  StreamSubscription<DatabaseEvent>? _driverLocationSubscription;

  @override
  void onInit() {
    super.onInit();
    trip.value = Get.arguments?['trip'] as RideModel?;
    if (trip.value != null) {
      _setupTripMarkersAndRoute();
      _startDriverLocationListener();
    }
  }

  @override
  void onClose() {
    _driverLocationSubscription?.cancel();
    super.onClose();
  }

  /// Setup start, end, and booked markers + initial polyline
  void _setupTripMarkersAndRoute() async {
    final t = trip.value;
    if (t == null) return;

    isLoading.value = true;

    markers.clear();
    polylines.clear();
    polylinePoints.clear();

    // Start marker
    markers.add(Marker(
      markerId: const MarkerId('start'),
      position: LatLng(t.fromLat, t.fromLong),
      infoWindow: InfoWindow(title: 'Start: ${t.from}',),
      icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
    ));

    // End marker
    markers.add(Marker(
      markerId: const MarkerId('end'),
      position: LatLng(t.toLat, t.toLong),
      infoWindow: InfoWindow(title: 'End: ${t.to}'),
      icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
    ));

    // Booked pickups
    for (int i = 0; i < t.bookings.length; i++) {
      final b = t.bookings[i];
      markers.add(Marker(
        markerId: MarkerId('customer_$i'),
        position: LatLng(b.pickupLat, b.pickupLon),
        infoWindow: InfoWindow(title: b.name, snippet: 'Pickup Point'),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
      ));
    }

    // Get initial polyline route
    await _fetchPolyline();
    isLoading.value = false;
  }

  /// Fetch polyline route using OSRM API
  Future<void> _fetchPolyline() async {
    final t = trip.value;
    if (t == null) return;

    List<String> coords = ['${t.fromLong},${t.fromLat}'];
    for (var b in t.bookings) {
      coords.add('${b.pickupLon},${b.pickupLat}');
    }
    coords.add('${t.toLong},${t.toLat}');
    final url =
        '$osrmApiUrl/${coords.join(';')}?geometries=geojson&overview=full';

    try {
      final res = await http.get(Uri.parse(url));
      if (res.statusCode == 200) {
        final data = json.decode(res.body);
        final geom = data['routes']?[0]?['geometry']?['coordinates'];
        if (geom != null && geom is List) {
          polylinePoints.value = geom
              .map((c) => LatLng(c[1].toDouble(), c[0].toDouble()))
              .toList();

          polylines.add(Polyline(
            polylineId: const PolylineId('trip_route'),
            points: polylinePoints,
            color: Colors.blue,
            width: 4,
          ));
        }
      }
    } catch (e) {
      print('Error fetching polyline: $e');
      _createFallbackPolyline();
    }
  }

  /// Fallback polyline if OSRM fails
  void _createFallbackPolyline() {
    final t = trip.value;
    if (t == null) return;

    List<LatLng> points = [LatLng(t.fromLat, t.fromLong)];
    points.addAll(t.bookings.map((b) => LatLng(b.pickupLat, b.pickupLon)));
    points.add(LatLng(t.toLat, t.toLong));

    polylinePoints.value = points;
    polylines.add(Polyline(
      polylineId: const PolylineId('trip_route'),
      points: polylinePoints,
      color: Colors.blue,
      width: 4,
      patterns: [PatternItem.dash(10), PatternItem.gap(5)],
    ));
  }

  /// Listen Firebase DB for driver location updates
  void _startDriverLocationListener() {
    final t = trip.value;
    if (t == null || t.status != 'started') return;

    _driverLocationSubscription =
        _db.child('liveTrips/${t.tripId}').onValue.listen((event) {
      final val = event.snapshot.value;
      if (val != null) {
        final data = Map<String, dynamic>.from(val as Map);
        driverLocation.value = data;
        _updateDriverMarker(data);
      }
    });
  }

  /// Update driver marker and animate camera + update polyline
  Future<void> _updateDriverMarker(Map<String, dynamic> loc) async {
    final lat = (loc['lat'] as num?)?.toDouble();
    final lng = (loc['lng'] as num?)?.toDouble();
    if (lat == null || lng == null) return;

    final driverLatLng = LatLng(lat, lng);

    // Remove old driver marker
    markers.removeWhere((m) => m.markerId.value == 'driver');

    final car = await _getDriverIcon();

    markers.add(Marker(
      markerId: const MarkerId('driver'),
      position: driverLatLng,
      infoWindow: const InfoWindow(title: 'Driver', snippet: 'Live Location'),
      icon: car,
    ));

    mapController?.animateCamera(CameraUpdate.newLatLng(driverLatLng));

    // Update polyline
    if (polylinePoints.isEmpty || polylinePoints.last != driverLatLng) {
      polylinePoints.add(driverLatLng);
      polylines.clear();
      polylines.add(Polyline(
        polylineId: const PolylineId('live_trip_polyline'),
        points: List.from(polylinePoints),
        color: Colors.orange,
        width: 5,
      ));
    }
  }

  void setMapController(GoogleMapController controller) {
    mapController = controller;
    fitMarkersInView();
  }

  Future<BitmapDescriptor> _getDriverIcon() async {
    return await BitmapDescriptor.fromAssetImage(
      const ImageConfiguration(size: Size(48, 48)),
      AppAssets.icCar,
    );
  }

  /// Fit all markers in camera view
  Future<void> fitMarkersInView() async {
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
        southwest: LatLng(minLat, minLng),
        northeast: LatLng(maxLat, maxLng),
      ),
      100,
    ));
  }

  /// Show modern trip ended dialog
  void showTripEndedDialog() {
    Get.defaultDialog(
      title: "Trip Completed",
      titleStyle: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold),
      content: Column(
        children: [
          Icon(Icons.check_circle_outline, color: Colors.green, size: 60.sp),
          SizedBox(height: 12.h),
          Text("The trip has ended successfully.",
              style: TextStyle(fontSize: 14.sp)),
          SizedBox(height: 20.h),
          ElevatedButton(
            onPressed: () => Get.back(),
            child: const Text("OK"),
          ),
        ],
      ),
      barrierDismissible: false,
    );
  }

  /// Manually refresh trip data (driver location + polyline)
  Future<void> refreshTrip() async {
    final t = trip.value;
    if (t == null) return;

    isLoading.value = true;

    try {
      // Fetch driver location
      final snapshot = await _db.child('liveTrips/${t.tripId}').get();
      if (snapshot.exists && snapshot.value != null) {
        final data = Map<String, dynamic>.from(snapshot.value as Map);
        driverLocation.value = data;
        await _updateDriverMarker(data);
      }

      // Refetch trip polyline
      await _fetchPolyline();

      Get.snackbar('Refreshed', 'Live trip data updated',
          snackPosition: SnackPosition.BOTTOM);
    } catch (e) {
      debugPrint("Error refreshing trip: $e");
      Get.snackbar('Error', 'Failed to refresh trip',
          snackPosition: SnackPosition.BOTTOM);
    } finally {
      isLoading.value = false;
    }
  }
}

class CustomerLiveTrackingScreen extends StatelessWidget {
  const CustomerLiveTrackingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(CustomerLiveTrackingController());

    return Scaffold(
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new_rounded),
                    onPressed: () => Get.back(),
                  ),
                  Expanded(
                    child: Text(
                      "Live Trip Tracking",
                      style: AppTextStyles.blackSize32SemiBold
                          .copyWith(fontSize: 20.sp),
                    ),
                  ),
                  AppSpacing.w24,
                  IconButton(
                    icon: const Icon(Icons.fit_screen),
                    onPressed: controller.fitMarkersInView,
                  ),
                  IconButton(
                    icon: const Icon(Icons.refresh),
                    tooltip: 'Refresh Trip Status',
                    onPressed: () => controller.refreshTrip(),
                  ),
                ],
              ),
            ),
            AppSpacing.h16,
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value) {
                  return const Center(child: CircularProgressIndicator());
                }

                return GoogleMap(
                  initialCameraPosition: CameraPosition(
                    target: controller.trip.value != null
                        ? LatLng(controller.trip.value!.fromLat,
                            controller.trip.value!.fromLong)
                        : const LatLng(0, 0),
                    zoom: 12,
                  ),
                  markers: controller.markers,
                  polylines: controller.polylines,
                  onMapCreated: controller.setMapController,
                  myLocationEnabled: true,
                  myLocationButtonEnabled: true,
                  mapType: MapType.normal,
                  compassEnabled: true,
                  trafficEnabled: false,
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
