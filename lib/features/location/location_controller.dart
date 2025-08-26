import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';

class LocationController extends GetxController {
  final Rx<Position?> currentPosition = Rx<Position?>(null);
  final isStreaming = false.obs;
  StreamSubscription<Position>? _positionStreamSubscription;

  @override
  void onInit() {
    super.onInit();
    checkPermissionsAndStart();
  }

  /// Check location permissions and services
  Future<void> checkPermissionsAndStart() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      Get.snackbar(
          "Error", "Location services are disabled. Please enable them.");
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        Get.snackbar("Error", "Location permission denied");
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      Get.snackbar(
        "Error",
        "Location permission permanently denied. Open settings to grant permission.",
        mainButton: TextButton(
          onPressed: () => Geolocator.openAppSettings(),
          child: const Text("Settings", style: TextStyle(color: Colors.white)),
        ),
      );
      return;
    }

    startStreaming();
  }

  /// Start live location streaming
  void startStreaming() {
    _positionStreamSubscription = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 3,
      ),
    ).listen((Position position) {
      currentPosition.value = position;
    });

    isStreaming.value = true;
  }

  /// Pause or resume the stream
  void toggleStreaming() {
    if (_positionStreamSubscription == null) return;

    if (_positionStreamSubscription!.isPaused) {
      _positionStreamSubscription!.resume();
      isStreaming.value = true;
    } else {
      _positionStreamSubscription!.pause();
      isStreaming.value = false;
    }
  }

  @override
  void onClose() {
    _positionStreamSubscription?.cancel();
    super.onClose();
  }
}
