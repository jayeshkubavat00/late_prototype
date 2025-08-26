import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:inter_city_mob/core/constants/app_spacing.dart';
import 'package:inter_city_mob/features/createTrip/create_trip_controller.dart';
import 'package:inter_city_mob/features/createTrip/location_picker_screen.dart';
import 'package:inter_city_mob/shared/theme/app_button.dart';
import 'package:inter_city_mob/shared/theme/app_textformfield.dart';
import 'package:inter_city_mob/shared/widgets/custom_app_bar.dart';

class CreateTripScreen extends GetView<TripController> {
  const CreateTripScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: customAppbar("Create Trip"),
      body: Padding(
        padding: EdgeInsets.all(16.sp),
        child: Obx(() {
          return Form(
            key: controller.formKey.value,
            child: SingleChildScrollView(
              child: Column(
                children: [
                  /// To Location
                  appTextFormField(
                    readOnly: true,
                    controller: controller.fromLocationController,
                    hint: "Select from location",
                    prefixIcon: const Icon(Icons.location_on),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "Please select destination location";
                      }
                      return null;
                    },
                    onTap: () async {
                      Get.to(LocationPickerScreen(
                        isFromLocation: true,
                        isBooker: false,
                      ));
                    },
                  ),
                  AppSpacing.h16,

                  /// From Location
                  appTextFormField(
                    readOnly: true,
                    controller: controller.toLocationController,
                    hint: "Select to location",
                    prefixIcon: const Icon(Icons.my_location),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "Please select starting location";
                      }
                      return null;
                    },
                    onTap: () {
                      Get.to(LocationPickerScreen(
                        isFromLocation: false,
                        isBooker: false,
                      ));
                    },
                  ),
                  AppSpacing.h16,

                  appTextFormField(
                    readOnly: true,
                    controller: controller.tripTimeController,
                    hint: "Select trip time",
                    keyboardType: TextInputType.text,
                    prefixIcon: const Icon(Icons.access_time_sharp),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "Please select trip times";
                      }
                      return null;
                    },
                    onTap: () => controller.pickTripDateTime(),
                  ),

                  // AppSpacing.h16,

                  // appTextFormField(
                  //   controller: controller.mobileNumberController,
                  //   hint: "Mobile number",
                  //   keyboardType: TextInputType.phone,
                  //   prefixIcon: const Icon(Icons.call),
                  //   validator: (value) {
                  //     if (value == null || value.isEmpty) {
                  //       return "Please enter mobile number";
                  //     }
                  //     return null;
                  //   },
                  // ),

                  AppSpacing.h16,
                  appTextFormField(
                    controller: controller.vehicleNameController,
                    hint: "Vehicle name",
                    prefixIcon: const Icon(Icons.directions_car),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "Please enter vehicle name";
                      }
                      return null;
                    },
                  ),
                  AppSpacing.h16,
                  appTextFormField(
                    controller: controller.vehicleNumberController,
                    hint: "Vehicle number",
                    prefixIcon: const Icon(Icons.directions_car),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "Please enter vehicle number";
                      }
                      return null;
                    },
                  ),
                  AppSpacing.h16,

                  /// Vehicle Number

                  /// Seats
                  // appTextFormField(
                  //   controller: controller.seatsController,
                  //   hint: "Enter available seats",
                  //   prefixIcon: const Icon(Icons.event_seat),
                  //   keyboardType: TextInputType.number,
                  //   validator: (value) {
                  //     if (value == null || value.isEmpty) {
                  //       return "Please enter number of seats";
                  //     }
                  //     if (int.tryParse(value) == null ||
                  //         int.parse(value) <= 0) {
                  //       return "Seats must be greater than 0";
                  //     }
                  //     return null;
                  //   },
                  // ),
                  // AppSpacing.h16,

                  // /// Price
                  // appTextFormField(
                  //   controller: controller.priceController,
                  //   hint: "Enter per seat price",
                  //   prefixIcon: const Icon(Icons.currency_rupee),
                  //   keyboardType: TextInputType.number,
                  //   validator: (value) {
                  //     if (value == null || value.isEmpty) {
                  //       return "Please enter seat price";
                  //     }
                  //     if (double.tryParse(value) == null ||
                  //         double.parse(value) <= 0) {
                  //       return "Price must be greater than 0";
                  //     }
                  //     return null;
                  //   },
                  // ),
                  AppSpacing.h16,
                  AppSpacing.h16,
                  AppSpacing.h16,
                  AppButton(
                    isLoading: controller.isLoading.value,
                    text: "Create Trip",
                    onPressed: () {
                      if (controller.formKey.value.currentState!.validate()) {
                        controller.createTrip();
                      }
                    },
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}
