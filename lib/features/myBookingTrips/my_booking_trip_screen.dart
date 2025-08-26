import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:inter_city_mob/core/constants/app_spacing.dart';
import 'package:inter_city_mob/core/services/app_auth_service.dart';
import 'package:inter_city_mob/features/chat/bindings/chat_bindings.dart';
import 'package:inter_city_mob/features/myBookingTrips/my_booking_trip_controller.dart';
import 'package:inter_city_mob/shared/extensions/app_helper.dart';
import 'package:inter_city_mob/shared/theme/app_button.dart';
import 'package:inter_city_mob/shared/theme/app_loader.dart';
import 'package:inter_city_mob/shared/theme/app_text_styles.dart';
import 'package:inter_city_mob/shared/theme/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../chat/screens/chat_screen.dart';
import '../home/models/ride_model.dart';
import 'customer_live_tracking_screen.dart';

class MyBookingsScreen extends GetView<MyBookingsController> {
  const MyBookingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            //
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
              child: Text(
                AppStrings.myBooking,
                style: AppTextStyles.blackSize32SemiBold
                    .copyWith(fontSize: 20.sp, fontWeight: FontWeight.w500),
              ),
            ),
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value) {
                  return const CommonLoader();
                }

                if (controller.bookings.isEmpty) {
                  return RefreshIndicator(
                    color: AppColors.background,
                    backgroundColor: AppColors.primary,
                    onRefresh: () async => controller.fetchMyBookings(),
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        SizedBox(
                          height: Get.height * 0.6,
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.event_busy,
                                    size: 72.sp, color: Colors.grey.shade400),
                                SizedBox(height: 16.h),
                                Text(
                                  AppStrings.noBookingRequests,
                                  style: AppTextStyles.blackSize16Medium,
                                ),
                                SizedBox(height: 8.h),
                                Text(
                                  AppStrings.pullToRefreshCheckAgain,
                                  style: AppTextStyles.greySize14Regular,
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
                  onRefresh: () async => controller.fetchMyBookings(),
                  child: ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.all(16.sp),
                    itemCount: controller.bookings.length,
                    itemBuilder: (context, index) {
                      final ride = controller.bookings[index];
                      return _buildBookingCard(ride);
                    },
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBookingCard(RideModel ride) {
    final firstBooking =
        (ride.bookings.isNotEmpty) ? ride.bookings.first : null;

    final status = firstBooking?.requestStatus ?? "pending";
    final driverName = ride.name;
    final seats = ride.seats.toString();
    final price = ride.price;
    final duration = ride.duration;

    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// Route
          Text(
            "${ride.to} → ${ride.from}",
            style: AppTextStyles.blackSize16Medium.copyWith(
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 8.h),

          /// Seats booked & Price
          Row(
            children: [
              _iconText(Icons.event_seat_outlined, "Seats: $seats"),
              SizedBox(width: 16.w),
              _iconText(Icons.attach_money, price),
              SizedBox(width: 16.w),
              _iconText(Icons.calendar_today, duration),
            ],
          ),
          SizedBox(height: 12.h),

          /// Status & Chat
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _statusChip(status),
              if (status.toLowerCase() == "approved" ||
                  status.toLowerCase() == "accepted")
                Expanded(
                  child: TextButton.icon(
                    onPressed: () {
                      Get.to(
                        () => ChatScreen(userName: driverName),
                        binding: ChatBindings(),
                        arguments: {
                          'otherUserId': ride.creatorId,
                        },
                      );
                    },
                    icon: const Icon(Icons.chat_bubble_outline),
                    label: Text(
                      "Chat with $driverName",
                      overflow: TextOverflow.ellipsis,
                    ),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      textStyle: AppTextStyles.blackSize16Medium.copyWith(
                        fontSize: 14.sp,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          AppSpacing.h16,
          if (status.toLowerCase() == "approved" ||
              status.toLowerCase() == "accepted")
            AppButton(
                text: "Track your driver",
                onPressed: () async {
                  final isTimeOut = await isOlderThan20Minutes(ride.createAt);
                  if (isTimeOut) {
                    log("Trip timeout");
                    await AppAuthService().removeTrip(ride.tripId);
                    await Get.find<MyBookingsController>().fetchMyBookings();
                  } else {
                    Get.to(() => const CustomerLiveTrackingScreen(),
                        arguments: {
                          'trip': ride,
                        });
                  }
                }),
        ],
      ),
    );
  }

  Widget _iconText(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 18.sp, color: Colors.grey.shade600),
        SizedBox(width: 6.w),
        Text(
          text,
          style: AppTextStyles.blackSize16Regular.copyWith(
            fontSize: 13.sp,
            color: Colors.grey.shade700,
          ),
        ),
      ],
    );
  }

  Widget _statusChip(String status) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: _getStatusColor(status).withOpacity(0.1),
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          fontSize: 12.sp,
          fontWeight: FontWeight.w600,
          color: _getStatusColor(status),
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Colors.orange;
      case 'accepted':
      case 'approved':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}
