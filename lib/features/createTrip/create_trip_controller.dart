import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../core/utils/app_snackbar.dart';

class TripController extends GetxController {
  /// Text fields
  final vehicleNumberController = TextEditingController();
  final tripTimeController = TextEditingController();

  final vehicleNameController = TextEditingController();
  final mobileNumberController = TextEditingController(text: "00000-00000");

  final seatsController = TextEditingController(text: "1");
  final priceController = TextEditingController(text: "0");
  final fromLocationController = TextEditingController();
  final toLocationController = TextEditingController();
  final Rx<GlobalKey<FormState>> formKey = GlobalKey<FormState>().obs;
  final _firestore = FirebaseFirestore.instance;

  double? fromLat;
  double? fromLon;
  double? toLat;
  double? toLon;

  final isLoading = false.obs;

  Future<void> createTrip() async {
    try {
      isLoading.value = true;
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) throw Exception("User not logged in");

      final tripData = {
        "creatorId": user.uid,
        "creatorName": user.displayName ?? "",
        "creatorEmail": user.email ?? "",
        "creatorMobileNumber": mobileNumberController.text,
        "creatorVehicleName": vehicleNameController.text,
        "fromLocation": {
          "fromAddress": fromLocationController.text,
          "lat": fromLat,
          "lon": fromLon,
        },
        "toAddress": {
          "city": toLocationController.text,
          "lat": toLat,
          "lon": toLon,
        },
        "vehicleNumber": vehicleNumberController.text.trim(),
        "seatsAvailable": int.tryParse(seatsController.text) ?? 0,
        "price": double.tryParse(priceController.text) ?? 0.0,
        "createdAt": FieldValue.serverTimestamp(),
        "status": "ongoing", // default value (ongoing, started, closed)
        "tripTime": tripTimeController.text,
      };

      await FirebaseFirestore.instance.collection("trips").add(tripData);
      Get.snackbar("✅ Success", "Trip created successfully");
      clearForm();
    } catch (e) {
      Get.snackbar("❌ Error", e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> pickTripDateTime() async {
    DateTime? pickedDate = await showDatePicker(
      context: Get.context!,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );

    if (pickedDate != null) {
      TimeOfDay? pickedTime = await showTimePicker(
        context: Get.context!,
        initialTime: TimeOfDay.now(),
      );

      if (pickedTime != null) {
        final tripDateTime = DateTime(
          pickedDate.year,
          pickedDate.month,
          pickedDate.day,
          pickedTime.hour,
          pickedTime.minute,
        );

        tripTimeController.text =
            DateFormat("dd MMM yyyy • hh:mm a").format(tripDateTime).toString();
      }
    }
  }

  void clearForm() {
    fromLocationController.clear();
    toLocationController.clear();
    mobileNumberController.clear();
    vehicleNumberController.clear();
    vehicleNameController.clear();
    seatsController.clear();
    priceController.clear();
    tripTimeController.clear();
    fromLat = null;
    fromLon = null;
    toLat = null;
    toLon = null;
  }

  @override
  void onClose() {
    vehicleNumberController.dispose();
    seatsController.dispose();
    priceController.dispose();
    super.onClose();
  }

  RxBool isGettingAddress = false.obs;
  Future<String?> getAddressFromLatLng(double lat, double lng) async {
    isGettingAddress.value = true;
    update();
    final url = Uri.parse(
        "https://nominatim.openstreetmap.org/reverse?lat=$lat&lon=$lng&format=json");

    final response = await http.get(url, headers: {
      "User-Agent": "FlutterApp" // Required by OSM
    });

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      isGettingAddress.value = false;
      update();
      return data["display_name"]; // Full formatted address
    } else {
      isGettingAddress.value = false;
      update();
      AppSnackbar.info('Failed to fetch location');
      throw Exception("Failed to fetch location");
    }
  }

  TextEditingController bookTripPhoneController = TextEditingController();
  TextEditingController bookTripPickupAddressController =
      TextEditingController();
  TextEditingController bookTripPickupLatController = TextEditingController();
  TextEditingController bookTripPickupLonController = TextEditingController();
  TextEditingController bookTripSeatsController =
      TextEditingController(text: "1");
  void clearBookingControllers() {
    bookTripPhoneController.clear();
    bookTripPickupAddressController.clear();
    bookTripPickupLatController.clear();
    bookTripPickupLonController.clear();
    bookTripSeatsController.clear();
  }

  final isRequestTripLoading = false.obs;
  Future<void> requestToBookTrip({
    required String tripId,
  }) async {
    try {
      isRequestTripLoading.value = true;
      update();
      final tripRef = _firestore.collection("trips").doc(tripId);
      final snapshot = await tripRef.get();

      if (!snapshot.exists) throw Exception("Trip not found");

      final tripData = snapshot.data()!;
      int seatsAvailable = tripData["seatsAvailable"] ?? 0;

      if (seatsAvailable <= 0) {
        Get.snackbar("❌ Error", "No seats available for this trip");
        return;
      }

      final user = FirebaseAuth.instance.currentUser;
      if (user == null) throw Exception("User not logged in");
      final double? pickupLat =
          double.tryParse(bookTripPickupLatController.text.trim());
      final double? pickupLon =
          double.tryParse(bookTripPickupLonController.text.trim());
      final booking = {
        "bookerId": user.uid,
        "name": user.displayName,
        "email": user.email,
        "seats": bookTripSeatsController.text,
        "phone": bookTripPhoneController.text.trim(),
        "pickupAddress": bookTripPickupAddressController.text.trim(),
        "pickupLat": pickupLat ?? 0.0, // fallback to 0.0 if parsing fails
        "pickupLon": pickupLon ?? 0.0,
        "request_status": "Pending", //(Pending or Approve, and Cancelled)
        "createdAt": DateTime.now().toString(),
      };

      await tripRef.update({
        "seatsAvailable": seatsAvailable - 1,
        "bookings": FieldValue.arrayUnion([booking]),
      });

      Get.snackbar("✅ Success", "Trip booked successfully!");
      clearBookingControllers();
    } catch (e) {
      Get.snackbar("❌ Error", e.toString());
    } finally {
      isRequestTripLoading.value = false;
      update();
    }
  }
}
