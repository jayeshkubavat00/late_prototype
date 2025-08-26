import 'dart:developer';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:inter_city_mob/core/constants/app_spacing.dart';
import 'package:inter_city_mob/core/constants/app_strings.dart';
import 'package:inter_city_mob/core/services/app_auth_service.dart';
import 'package:inter_city_mob/core/utils/app_snackbar.dart';
import 'package:inter_city_mob/features/bookTrip/book_trip_screen.dart';
import 'package:inter_city_mob/features/home/controllers/home_controller.dart';
import 'package:inter_city_mob/features/home/models/ride_model.dart';
import 'package:inter_city_mob/shared/theme/app_button.dart';
import 'package:inter_city_mob/shared/theme/app_colors.dart';
import 'package:inter_city_mob/shared/theme/app_text_styles.dart';
import '../../../shared/extensions/app_helper.dart';
import '../../createTrip/create_trip_binding.dart';

Widget rideListTile(
  RideModel ride,
) {
  final String name = ride.name;
  final String image = ride.image;
  final String car = ride.car;
  final String vehicleNumber = ride.vehicleNumber;
  final String from = ride.from;
  final String to = ride.to;
  final String duration = ride.duration;
  final String seats = ride.seats;
  final String price = ride.price;
  final String creatorId = ride.creatorId;
  String status = ride.status;

  return Container(
    width: double.infinity,
    margin: EdgeInsets.only(bottom: 16.h),
    padding: EdgeInsets.all(14.r),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16.r),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.08),
          blurRadius: 8,
          offset: const Offset(0, 4),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 🔹 Top row: Avatar + Name + Car + Price
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 28.r,
              backgroundColor: AppColors.primary,
              child: image.isNotEmpty
                  ? ClipOval(
                      child: CachedNetworkImage(
                        imageUrl: image,
                        fit: BoxFit.cover,
                        width: 50.w,
                        height: 50.w,
                        placeholder: (context, url) => Center(
                          child: SizedBox(
                              width: 18.w,
                              height: 18.w,
                              child: CircularProgressIndicator(strokeWidth: 2)),
                        ),
                        errorWidget: (context, url, error) => Center(
                          child: Text(
                            name.isNotEmpty
                                ? name.substring(0, 1).toUpperCase()
                                : "?",
                            style: AppTextStyles.blackSize16Medium.copyWith(
                              color: AppColors.onWarning,
                              fontSize: 18.sp,
                            ),
                          ),
                        ),
                      ),
                    )
                  : Center(
                      child: Text(
                        name.isNotEmpty
                            ? name.substring(0, 1).toUpperCase()
                            : "?",
                        style: AppTextStyles.blackSize16Medium.copyWith(
                          color: AppColors.onWarning,
                          fontSize: 18.sp,
                        ),
                      ),
                    ),
            ),
            AppSpacing.w12,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name,
                      style: AppTextStyles.blackSize16Medium
                          .copyWith(fontSize: 17.sp)),
                  Text("$car • $vehicleNumber",
                      style: AppTextStyles.blackSize16Regular
                          .copyWith(fontSize: 14.sp, color: Colors.grey)),
                ],
              ),
            ),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20.r),
              ),
              child: Text(
                "₹$price",
                style: AppTextStyles.blackSize16Medium.copyWith(
                  fontSize: 15.sp,
                  color: AppColors.primary,
                ),
              ),
            ),
          ],
        ),

        AppSpacing.h16,

        // 🔹 From -> To route
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Column(
              children: [
                Icon(Icons.circle, size: 12.sp, color: AppColors.primary),
                Container(
                  width: 2,
                  height: 20.h,
                  color: AppColors.primary.withOpacity(0.5),
                ),
                Icon(Icons.location_on, size: 16.sp, color: Colors.redAccent),
              ],
            ),
            AppSpacing.w12,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(from,
                      style: AppTextStyles.blackSize16Medium
                          .copyWith(fontSize: 14.sp)),
                  AppSpacing.h8,
                  Text(to,
                      style: AppTextStyles.blackSize16Medium
                          .copyWith(fontSize: 14.sp, color: Colors.grey)),
                ],
              ),
            ),
          ],
        ),

        AppSpacing.h16,

        // 🔹 Seats, Duration, Status
        Wrap(
          runSpacing: 10,
          spacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.event_seat, size: 18.sp, color: AppColors.primary),
                AppSpacing.w6,
                Text("$seats ${AppStrings.seat}",
                    style: AppTextStyles.blackSize16Regular
                        .copyWith(fontSize: 13.sp)),
              ],
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.access_time, size: 18.sp, color: AppColors.primary),
                AppSpacing.w6,
                Text(duration,
                    style: AppTextStyles.blackSize16Regular
                        .copyWith(fontSize: 13.sp)),
              ],
            ),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
              decoration: BoxDecoration(
                color: status == "ongoing"
                    ? Colors.orange.withValues(alpha: 0.1)
                    : status == "started"
                        ? Colors.green.withValues(alpha: 0.1)
                        : Colors.red.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20.r),
              ),
              child: Text(
                status.toUpperCase(),
                style: TextStyle(
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w600,
                  color: status == "ongoing"
                      ? Colors.orange
                      : status == "started"
                          ? Colors.green
                          : Colors.red,
                ),
              ),
            ),
          ],
        ),

        AppSpacing.h12,

        // 🔹 Book Button
        AppButton(
          isOutlined: true,
          text: "Book",
          onPressed: () async {
            final isTimeOut =
                await isOlderThan20Minutes(ride.createAt.toString());
            log("is timeout ==> $isTimeOut");
            if (isTimeOut) {
              await AppAuthService().removeTrip(ride.tripId);
              await Get.find<HomeController>().getRidesData();
            } else {
              final currentUserId = FirebaseAuth.instance.currentUser?.uid;
              if (currentUserId != null && currentUserId != creatorId) {
                Get.to(
                  () => BookTripScreen(tripData: ride),
                  binding: TripBinding(),
                );
              } else {
                AppSnackbar.info(
                    "This is your own trip. You cannot book your own trip.");
              }
            }
          },
        ),
      ],
    ),
  );
}
