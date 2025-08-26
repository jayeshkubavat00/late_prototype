import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:inter_city_mob/features/home/models/ride_model.dart';

import '../../core/constants/app_spacing.dart';
import '../../shared/theme/app_button.dart';
import '../../shared/theme/app_textformfield.dart';
import '../../shared/widgets/custom_app_bar.dart';
import '../createTrip/create_trip_controller.dart';
import '../createTrip/location_picker_screen.dart';

class BookTripScreen extends GetView<TripController> {
  final RideModel tripData;
  const BookTripScreen({super.key, required this.tripData});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: customAppbar("Request to Book"),
      body: Padding(
        padding: EdgeInsets.all(16.sp),
        child: Obx(() {
          return Form(
            key: controller.formKey.value,
            child: SingleChildScrollView(
              child: Column(
                children: [
                  AppSpacing.h16,
                  appTextFormField(
                    controller: controller.bookTripPickupAddressController,
                    hint: "Pickup Location",
                    readOnly: true,
                    prefixIcon: const Icon(Icons.location_on),
                    validator: (value) => value == null || value.isEmpty
                        ? "Select pickup location"
                        : null,
                    onTap: () {
                      double fromLat = tripData.fromLat;
                      double fromLon = tripData.fromLong;
                      double toLat = tripData.toLat;
                      double toLon = tripData.toLong;

// Log all values
                      print("tripData.fromLat: $fromLat");
                      print("tripData.fromLong: $fromLon");
                      print("tripData.toLat: $toLat");
                      print("tripData.toLong: $toLon");

                      if (fromLat != 0.0 &&
                          fromLon != 0.0 &&
                          toLat != 0.0 &&
                          toLon != 0.0) {
                        Get.to(LocationPickerScreen(
                          isFromLocation: false,
                          start: LatLng(fromLat, fromLon),
                          end: LatLng(toLat, toLon),
                          isBooker: true,
                        ));
                      } else {
                        Get.snackbar(
                            "Error", "Invalid coordinates for this trip");
                      }
                    },
                  ),
                  AppSpacing.h16,
                  // appTextFormField(
                  //   controller: controller.bookTripSeatsController,
                  //   hint: "Seat",
                  //   keyboardType: TextInputType.number,
                  //   prefixIcon: const Icon(Icons.event_seat),
                  //   validator: (value) {
                  //     if (value == null || value.isEmpty) {
                  //       return "Enter number of seats";
                  //     }

                  //     final seatCount = int.tryParse(value);
                  //     if (seatCount == null) {
                  //       return "Enter a valid number";
                  //     }

                  //     if (seatCount <= 0) {
                  //       return "Seats must be greater than 0";
                  //     }

                  //     if (seatCount > int.parse(tripData.seats.toString())) {
                  //       return "Only ${tripData.seats} seats available";
                  //     }

                  //     return null; // valid
                  //   },
                  // ),
                  // AppSpacing.h16,
                  appTextFormField(
                    controller: controller.bookTripPhoneController,
                    hint: "Phone Number",
                    keyboardType: TextInputType.phone,
                    prefixIcon: const Icon(Icons.call),
                    validator: (value) => value == null || value.isEmpty
                        ? "Enter your phone"
                        : null,
                  ),
                  AppSpacing.h16,
                  AppSpacing.h16,
                  AppButton(
                    isLoading: controller.isRequestTripLoading.value,
                    text: "Request to Book",
                    onPressed: () {
                      if (controller.formKey.value.currentState!.validate()) {
                        controller.requestToBookTrip(
                            tripId: tripData.tripId.toString());
                      }
                    },
                  )
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}
