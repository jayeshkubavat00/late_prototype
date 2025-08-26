import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:inter_city_mob/features/createTrip/create_trip_controller.dart';
import 'package:inter_city_mob/shared/theme/app_assets.dart';
import 'package:inter_city_mob/shared/theme/app_button.dart';

class LocationPickerScreen extends StatefulWidget {
  final bool isFromLocation;
  final bool isBooker;
  final LatLng? start;
  final LatLng? end;

  const LocationPickerScreen({
    super.key,
    required this.isFromLocation,
    required this.isBooker,
    this.start,
    this.end,
  });

  @override
  State<LocationPickerScreen> createState() => _LocationPickerScreenState();
}

class _LocationPickerScreenState extends State<LocationPickerScreen> {
  final Completer<GoogleMapController> _controllerCompleter = Completer();
  GoogleMapController? _mapController;

  LatLng? selectedLatLng;
  final Set<Polyline> _polylines = {};
  final RxBool _isLoadingRoute = false.obs;

  final CameraPosition initialPosition = const CameraPosition(
    target: LatLng(22.3039, 70.8022),
    zoom: 12,
  );

  @override
  void initState() {
    super.initState();
    if (widget.end != null) {
      selectedLatLng = widget.end;
    }
  }

  @override
  Widget build(BuildContext context) {
    final TripController tripController = Get.find<TripController>();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isFromLocation
            ? "Select From Location"
            : "Select To Location"),
      ),
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: initialPosition,
            onMapCreated: (controller) {
              _mapController = controller;
              _controllerCompleter.complete(controller);

              // Draw initial route if start & end exist
              if (widget.start != null && selectedLatLng != null) {
                _drawRoute(widget.start!, selectedLatLng!);
              }
            },
            onTap: (latLng) {
              setState(() {
                selectedLatLng = latLng;
              });

              // Redraw route dynamically from start to selected point
              // if (widget.start != null && selectedLatLng != null) {
              //   _drawRoute(widget.start!, selectedLatLng!);
              // }
            },
            markers: {
              if (widget.start != null)
                Marker(
                  markerId: const MarkerId("start"),
                  position: widget.start!,
                  icon: AssetMapBitmap(
                    AppAssets.icCar,
                    height: 25.h,
                    width: 25.w,
                  ),
                ),
              if (selectedLatLng != null)
                Marker(
                  markerId: const MarkerId("selected_location"),
                  position: selectedLatLng!,
                  icon: BitmapDescriptor.defaultMarkerWithHue(
                      BitmapDescriptor.hueRed),
                ),
              if (widget.end != null)
                Marker(
                  markerId: const MarkerId("end"),
                  position: widget.end!,
                  icon: BitmapDescriptor.defaultMarkerWithHue(
                      BitmapDescriptor.hueGreen),
                ),
            },
            polylines: _polylines,
          ),
          Positioned(
            bottom: 20,
            left: 20,
            right: 20,
            child: Obx(() {
              return AppButton(
                text: _isLoadingRoute.value
                    ? "Loading Route..."
                    : "Confirm Location",
                isLoading: tripController.isGettingAddress.value,
                onPressed: () async {
                  if (selectedLatLng == null) return;

                  final lat = selectedLatLng!.latitude;
                  final lng = selectedLatLng!.longitude;
                  final name =
                      await tripController.getAddressFromLatLng(lat, lng);

                  if (widget.isBooker) {
                    tripController.bookTripPickupLatController.text =
                        lat.toString();
                    tripController.bookTripPickupLonController.text =
                        lng.toString();
                    tripController.bookTripPickupAddressController.text =
                        name.toString();
                  } else if (widget.isFromLocation) {
                    tripController.fromLat = lat;
                    tripController.fromLon = lng;
                    tripController.fromLocationController.text =
                        name.toString();
                  } else {
                    tripController.toLat = lat;
                    tripController.toLon = lng;
                    tripController.toLocationController.text = name.toString();
                  }

                  tripController.update();
                  Get.back();
                },
              );
            }),
          ),
        ],
      ),
    );
  }

  Future<void> _drawRoute(LatLng start, LatLng end) async {
    _isLoadingRoute.value = true;

    try {
      final url = Uri.parse(
          'https://router.project-osrm.org/route/v1/driving/${start.longitude},${start.latitude};${end.longitude},${end.latitude}?overview=full&geometries=polyline&steps=true');
      final response = await http.get(url).timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) {
        throw Exception('Route API error: ${response.statusCode}');
      }

      final data = jsonDecode(response.body);

      if (data['routes'] == null || data['routes'].isEmpty) {
        throw Exception('No route found between the locations');
      }

      final route = data['routes'][0];
      final encodedPolyline = route['geometry'] as String;
      final points = _decodePolyline(encodedPolyline);

      _polylines.clear();
      _polylines.add(Polyline(
        polylineId: const PolylineId('main_route'),
        color: Colors.blue,
        width: 5,
        points: points,
        jointType: JointType.round,
        endCap: Cap.roundCap,
        startCap: Cap.roundCap,
      ));

      await _fitRouteInCamera(points);
      setState(() {});
    } catch (e) {
      log("Error drawing route: $e");
    } finally {
      _isLoadingRoute.value = false;
    }
  }

  Future<void> _fitRouteInCamera(List<LatLng> points) async {
    if (_mapController == null || points.isEmpty) return;

    try {
      double minLat = points.first.latitude;
      double maxLat = points.first.latitude;
      double minLng = points.first.longitude;
      double maxLng = points.first.longitude;

      for (final point in points) {
        minLat = math.min(minLat, point.latitude);
        maxLat = math.max(maxLat, point.latitude);
        minLng = math.min(minLng, point.longitude);
        maxLng = math.max(maxLng, point.longitude);
      }

      final bounds = LatLngBounds(
        southwest: LatLng(minLat, minLng),
        northeast: LatLng(maxLat, maxLng),
      );

      await _mapController!.animateCamera(
        CameraUpdate.newLatLngBounds(bounds, 100.0),
      );
    } catch (e) {
      log('Error fitting route in camera: $e');
    }
  }

  List<LatLng> _decodePolyline(String encoded) {
    final List<LatLng> polyline = [];
    int index = 0, lat = 0, lng = 0;

    while (index < encoded.length) {
      int b, shift = 0, result = 0;

      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1F) << shift;
        shift += 5;
      } while (b >= 0x20);
      final int deltaLat = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      lat += deltaLat;

      shift = 0;
      result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1F) << shift;
        shift += 5;
      } while (b >= 0x20);
      final int deltaLng = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      lng += deltaLng;

      polyline.add(LatLng(lat / 1e5, lng / 1e5));
    }

    return polyline;
  }
}
