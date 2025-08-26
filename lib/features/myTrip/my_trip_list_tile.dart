import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:inter_city_mob/core/constants/app_spacing.dart';
import 'package:inter_city_mob/core/constants/app_strings.dart';
import 'package:inter_city_mob/features/home/models/ride_model.dart';
import 'package:inter_city_mob/features/myTrip/my_trip_controller.dart';
import 'package:inter_city_mob/shared/theme/app_button.dart';
import 'package:inter_city_mob/shared/theme/app_colors.dart';
import 'package:inter_city_mob/shared/theme/app_text_styles.dart';

Widget myTripListTile(RideModel ride,
    {required MyTripsController controller, required void Function() onTap}) {
  final rideName = ride.name;
  final rideImage = ride.image;
  final rideCar = ride.car;
  final rideVehicleNumber = ride.vehicleNumber;
  final ridePrice = ride.price;
  final rideFrom = ride.from;
  final rideTo = ride.to;
  final rideSeats = ride.seats.toString();
  final rideDuration = ride.duration;
  String status = ride.status;

  return Container(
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
          children: [
            CircleAvatar(
              radius: 28.r,
              backgroundColor: AppColors.primary,
              child: rideImage.isNotEmpty
                  ? ClipOval(
                      child: CachedNetworkImage(
                        imageUrl: rideImage,
                        fit: BoxFit.cover,
                        width: 50.w,
                        height: 50.w,
                        placeholder: (context, url) =>
                            const Center(child: CircularProgressIndicator()),
                        errorWidget: (context, url, error) => Center(
                          child: Text(
                            rideName.substring(0, 1).toUpperCase(),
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
                        rideName.substring(0, 1).toUpperCase(),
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
                  Text(
                    rideName,
                    style: AppTextStyles.blackSize16Medium
                        .copyWith(fontSize: 17.sp),
                  ),
                  Text(
                    "$rideCar • $rideVehicleNumber",
                    style: AppTextStyles.blackSize16Regular
                        .copyWith(fontSize: 14.sp, color: Colors.grey),
                  ),
                ],
              ),
            ),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20.r),
              ),
              child: Text(
                "₹$ridePrice",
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
          crossAxisAlignment: CrossAxisAlignment.start,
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
                  Text(
                    rideFrom,
                    style: AppTextStyles.blackSize16Medium
                        .copyWith(fontSize: 14.sp),
                  ),
                  AppSpacing.h8,
                  Text(
                    rideTo,
                    style: AppTextStyles.blackSize16Medium
                        .copyWith(fontSize: 14.sp, color: Colors.grey),
                  ),
                ],
              ),
            ),
          ],
        ),
        AppSpacing.h16,

        // 🔹 Seats, Duration, Status
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(Icons.event_seat, size: 18.sp, color: AppColors.primary),
                AppSpacing.w6,
                Text("$rideSeats ${AppStrings.seat}",
                    style: AppTextStyles.blackSize16Regular
                        .copyWith(fontSize: 13.sp)),
              ],
            ),
            Row(
              children: [
                Icon(Icons.access_time, size: 18.sp, color: AppColors.primary),
                AppSpacing.w6,
                Text(rideDuration,
                    style: AppTextStyles.blackSize16Regular
                        .copyWith(fontSize: 13.sp)),
              ],
            ),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
              decoration: BoxDecoration(
                color: status == "ongoing"
                    ? Colors.orange.withOpacity(0.1)
                    : status == "started"
                        ? Colors.green.withOpacity(0.1)
                        : Colors.red.withOpacity(0.1),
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
        AppSpacing.h16,

        // 🔹 Bookings List (null-safe)
        Column(
          children: (ride.bookings).map<Widget>((booking) {
            final bookingName = booking.name;
            final bookingEmail = booking.email;
            // final bookingPhone = booking.phone;
            final bookingSeats = booking.seats.toString();
            final bookingStatus = booking.requestStatus;

            return Container(
              margin: EdgeInsets.only(bottom: 12.h),
              padding: EdgeInsets.all(16.r),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(
                  color: Colors.black.withOpacity(0.05),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 🔹 Header: Name + Status
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          bookingName,
                          style: AppTextStyles.blackSize16Medium.copyWith(
                              fontSize: 16.sp, fontWeight: FontWeight.w600),
                        ),
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 10.w, vertical: 4.h),
                        decoration: BoxDecoration(
                          color: bookingStatus.toLowerCase() == "pending"
                              ? Colors.orange.withOpacity(0.1)
                              : bookingStatus.toLowerCase() == "accepted"
                                  ? Colors.green.withOpacity(0.1)
                                  : Colors.red.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Text(
                          bookingStatus.toUpperCase(),
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w600,
                            color: bookingStatus.toLowerCase() == "pending"
                                ? Colors.orange
                                : bookingStatus.toLowerCase() == "accepted"
                                    ? Colors.green
                                    : Colors.red,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 8.h),

                  // 🔹 Contact info
                  Row(
                    children: [
                      Icon(Icons.email_outlined,
                          size: 18.sp, color: Colors.grey.shade600),
                      SizedBox(width: 6.w),
                      Expanded(
                        child: Text(
                          bookingEmail,
                          style: AppTextStyles.blackSize16Regular
                              .copyWith(fontSize: 13.sp, color: Colors.grey),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 4.h),
                  // Row(
                  //   children: [
                  //     Icon(Icons.phone_outlined,
                  //         size: 18.sp, color: Colors.grey.shade600),
                  //     SizedBox(width: 6.w),
                  //     Text(
                  //       bookingPhone,
                  //       style: AppTextStyles.blackSize16Regular
                  //           .copyWith(fontSize: 13.sp, color: Colors.grey),
                  //     ),
                  //   ],
                  // ),
                  // SizedBox(height: 4.h),
                  Row(
                    children: [
                      Icon(Icons.event_seat_outlined,
                          size: 18.sp, color: Colors.grey.shade600),
                      SizedBox(width: 6.w),
                      Text(
                        "Seats: $bookingSeats",
                        style: AppTextStyles.blackSize16Regular
                            .copyWith(fontSize: 13.sp, color: Colors.grey),
                      ),
                    ],
                  ),
                  SizedBox(height: 12.h),

                  // 🔹 Action Buttons
                  (bookingStatus.toLowerCase() == "approved" ||
                          bookingStatus.toLowerCase() ==
                              "Rejected".toLowerCase())
                      ? const SizedBox.shrink()
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton.icon(
                              onPressed: () {
                                controller.approveBooking(
                                  ride.tripId,
                                  bookingEmail,
                                );
                              },
                              icon: Icon(Icons.check, color: AppColors.primary),
                              label: Text(
                                "Accept",
                                style: TextStyle(color: AppColors.primary),
                              ),
                            ),
                            SizedBox(width: 12.w),
                            TextButton.icon(
                              onPressed: () {
                                controller.rejectBooking(
                                  ride.tripId,
                                  bookingEmail,
                                );
                              },
                              icon: const Icon(Icons.close, color: Colors.red),
                              label: const Text(
                                "Reject",
                                style: TextStyle(color: Colors.red),
                              ),
                            ),
                          ],
                        ),
                ],
              ),
            );
          }).toList(),
        ),
        ride.status.toString() == "trip-end"
            ? SizedBox.shrink()
            : Padding(
                padding: EdgeInsets.only(top: 16.h),
                child:
                    AppButton(text: "Start trip as Driver", onPressed: onTap),
              ),
      ],
    ),
  );
}
