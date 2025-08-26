import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../models/ride_model.dart';

class HomeController extends GetxController {
  // Observables
  RxBool isFrom = false.obs;
  RxBool isTo = false.obs;

// Toggle functions
  Future<void> toggleFrom() async {
    isFrom.value = !isFrom.value;
    update();
  }

  Future<void> toggleTo() async {
    isTo.value = !isTo.value;
    update();
  }

  Future<void> addFrom(String value) async {
    toggleFrom();
    fromController.text = value;
    update();
  }

  Future<void> addTo(String value) async {
    toggleTo();
    toController.text = value;
    update();
  }

  final selectedDate = DateTime.now().obs;
  String toAddress =
      "HBT Medical College And Dr. R N Cooper Municipal General Hospital";
  String fromAddress = "HBTMC New Boys & Girls Hostel";
  TextEditingController fromController = TextEditingController(
      text:
          "HBT Medical College And Dr. R N Cooper Municipal General Hospital");

  TextEditingController toController =
      TextEditingController(text: "HBTMC New Boys & Girls Hostel");
  String get formattedDate =>
      DateFormat('EEE, MMM d').format(selectedDate.value);

  void swapAddress() {
    final temp = toController.text;
    toController.clear();
    toController.text = fromController.text;
    fromController.clear();
    fromController.text = temp;
    update();
  }

  /// open date picker
  Future<void> pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: Get.context!,
      initialDate: selectedDate.value,
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );
    if (picked != null && picked != selectedDate.value) {
      selectedDate.value = picked;
    }
  }

  /// Time
  final selectedTime = TimeOfDay.now().obs;
  String get formattedTime {
    final now = DateTime.now();
    final dt = DateTime(
      now.year,
      now.month,
      now.day,
      selectedTime.value.hour,
      selectedTime.value.minute,
    );
    return DateFormat('hh:mm a').format(dt); // Example: 08:30 PM
  }

  Future<void> pickTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: Get.context!,
      initialTime: selectedTime.value,
    );
    if (picked != null && picked != selectedTime.value) {
      selectedTime.value = picked;
    }
  }

  RxList<RideModel> filterRides = <RideModel>[].obs;
  RxList<RideModel> filterFromRides = <RideModel>[].obs;
  RxList<RideModel> filterToRides = <RideModel>[].obs;
  final RxList<RideModel> rides = <RideModel>[].obs;
  final _firestore = FirebaseFirestore.instance;

  RxBool isLoading = false.obs;
  @override
  void onInit() async {
    await getRidesData();
    super.onInit();
  }

  Future<void> getRidesData() async {
    try {
      isLoading.value = true;
      update();

      final snapshot = await _firestore.collection("trips").get();

      final ridesList = snapshot.docs
          .map((doc) => RideModel.fromFirestore(doc)) // ✅ pass full doc
          .toList();

      filterRides
        ..clear()
        ..addAll(ridesList);
      filterFromRides
        ..clear()
        ..addAll(ridesList);
      filterToRides
        ..clear()
        ..addAll(ridesList);

      update();
    } catch (e) {
      debugPrint("Error fetching rides: $e");
    } finally {
      isLoading.value = false;
      update();
    }
  }

// (optional) small helper to normalize strings for safer matching
  String _norm(String s) =>
      s.toLowerCase().replaceAll(RegExp(r'\s+'), ' ').trim();

  Future<void> applyRideFilter() async {
    final fromQ = _norm(fromController.text);
    final toQ = _norm(toController.text);

    // If both fields empty -> show all rides
    if (fromQ.isEmpty && toQ.isEmpty) {
      filterRides.assignAll(rides);
      log('applyRideFilter: empty query -> ${filterRides.length} items');
      update(); // only needed if you use GetBuilder; Obx doesn't need this
      return;
    }

    final filtered = rides.where((ride) {
      final f = _norm(ride.from.toString());
      final t = _norm(ride.to.toString());

      final matchesFrom = fromQ.isEmpty || f.contains(fromQ);
      final matchesTo = toQ.isEmpty || t.contains(toQ);
      return matchesFrom && matchesTo;
    }).toList();

    filterRides.assignAll(filtered);
    log('applyRideFilter: from="$fromQ", to="$toQ" -> ${filterRides.length} items');
    update(); // keep if your UI uses GetBuilder; remove if using Obx on filterRides
  }

  Future<void> searchRidesByFrom(String from) async {
    final filterFrom = rides.where((ride) {
      return ride.from.toString().toLowerCase().contains(from.toLowerCase());
    }).toList();
    filterFromRides.clear();
    filterFromRides.addAll(filterFrom);
    update();
  }

  Future<void> searchRidesByTo(String to) async {
    final filter = rides.where((ride) {
      return ride.to.toString().toLowerCase().contains(to.toLowerCase());
    }).toList();
    filterToRides.clear();
    filterToRides.addAll(filter);
    update();
  }

  Future<void> refreshRides() async {
    // fromController.clear();
    // toController.clear();
    filterRides.clear();
    await getRidesData();
    update();
  }
}
