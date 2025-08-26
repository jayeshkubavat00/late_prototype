import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:inter_city_mob/core/constants/app_spacing.dart';
import 'package:inter_city_mob/core/utils/app_snackbar.dart';
import 'package:inter_city_mob/features/home/models/ride_model.dart';
import 'package:inter_city_mob/features/myTrip/my_trip_controller.dart';
import 'package:inter_city_mob/features/myTrip/my_trip_list_tile.dart';
import 'package:inter_city_mob/features/start_trip/start_trip_screen.dart';
import 'package:inter_city_mob/shared/theme/app_loader.dart';

import '../../core/constants/app_strings.dart';
import '../../core/routes/app_router.dart';
import '../../core/services/app_auth_service.dart';
import '../../shared/extensions/app_helper.dart';
import '../../shared/theme/app_colors.dart';
import '../../shared/theme/app_text_styles.dart';

class MyTripScreen extends GetView<MyTripsController> {
  const MyTripScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// Custom App Bar Row
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
              child: Text(
                AppStrings.myTrips,
                style:
                    AppTextStyles.blackSize32SemiBold.copyWith(fontSize: 20.sp),
              ),
            ),

            /// Trip List Section
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value) {
                  return const Center(child: CommonLoader());
                }

                if (controller.trips.isEmpty) {
                  return RefreshIndicator(
                    color: AppColors.background,
                    backgroundColor: AppColors.primary,
                    onRefresh: () async => await controller.fetchTrips(),
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        SizedBox(
                          height: Get.height * 0.6, // centers better
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              mainAxisSize: MainAxisSize.max,
                              children: [
                                Icon(Icons.airport_shuttle_rounded,
                                    size: 72, color: Colors.grey.shade400),
                                AppSpacing.h16,
                                Text(
                                  AppStrings.noTripsFoundTitle,
                                  style: TextStyle(
                                    fontSize: 20.sp,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                AppSpacing.h8,
                                Text(
                                  AppStrings.noTripsFoundSubtitle,
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                                AppSpacing.h4,
                                Text(
                                  AppStrings.noTripsFoundHint,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    color: Colors.grey.shade500,
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  color: AppColors.background,
                  backgroundColor: AppColors.primary,
                  onRefresh: () async => await controller.fetchTrips(),
                  child: ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding:
                        EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                    itemCount: controller.trips.length,
                    itemBuilder: (context, index) {
                      final trip = controller.trips[index];
                      final ride = RideModel.fromFirestore(trip);

                      return myTripListTile(
                        ride,
                        controller: controller,
                        onTap: () async {
                          final isTimeOut = await isOlderThan20Minutes(
                              ride.createAt.toString());
                          log("is timeout ==> $isTimeOut");
                          if (isTimeOut) {
                            await AppAuthService().removeTrip(ride.tripId);
                            await Get.find<MyTripsController>().fetchTrips();
                          } else {
                            Get.to(StartTripScreen(tripId: trip.id));
                          }
                        },
                      );
                    },
                  ),
                );
              }),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        elevation: 0,
        backgroundColor: AppColors.primary,
        onPressed: () => Get.toNamed(AppRoutes.createTrip),
        child: const Icon(
          Icons.add,
          color: AppColors.background,
        ),
      ),
    );
  }
}
