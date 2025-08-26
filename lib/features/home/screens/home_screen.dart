import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:inter_city_mob/core/constants/app_spacing.dart';
import 'package:inter_city_mob/core/constants/app_strings.dart';
import 'package:inter_city_mob/features/home/controllers/home_controller.dart';
import 'package:inter_city_mob/features/home/screens/from_screen.dart';
import 'package:inter_city_mob/features/home/screens/to_screen.dart';
import 'package:inter_city_mob/shared/theme/app_button.dart';
import 'package:inter_city_mob/shared/theme/app_text_styles.dart';
import 'package:inter_city_mob/shared/theme/app_textformfield.dart';
import '../../../shared/theme/app_colors.dart';
import '../../../shared/theme/app_loader.dart';
import 'ride_list_tile.dart';

class HomeScreen extends GetView<HomeController> {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Obx(() {
          if (controller.isTo.value) return ToScreen();
          if (controller.isFrom.value) return FromScreen();

          return RefreshIndicator(
            color: AppColors.background,
            backgroundColor: AppColors.primary,
            onRefresh: () async => controller.refreshRides(),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.symmetric(vertical: 24.h, horizontal: 24.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ─── Header ───
                  Text(
                    AppStrings.appName,
                    style: AppTextStyles.blackSize32SemiBold
                        .copyWith(letterSpacing: 0.5),
                  ),
                  AppSpacing.h16,

                  // ─── From field ───
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      Column(
                        children: [
                          appTextFormField(
                            readOnly: true,
                            // onTap: controller.toggleFrom,
                            hint: AppStrings.from,
                            controller: controller.fromController,
                            prefixIcon: const Icon(Icons.search),
                          ),
                          AppSpacing.h8,

                          // ─── To field ───

                          appTextFormField(
                            readOnly: true,
                            // onTap: controller.toggleTo,
                            hint: AppStrings.to,
                            controller: controller.toController,
                            prefixIcon: const Icon(Icons.location_city_rounded),
                          ),
                        ],
                      ),
                      Center(
                        child: Padding(
                          padding: EdgeInsets.only(right: 12.w),
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: IconButton(
                                color: AppColors.background,
                                style: ButtonStyle(
                                    backgroundColor: WidgetStatePropertyAll(
                                        AppColors.primary)),
                                onPressed: () => controller.swapAddress(),
                                icon: Icon(Icons.swap_vert)),
                          ),
                        ),
                      ),
                    ],
                  ),

                  AppSpacing.h16,

                  // ─── Date & Time ───
                  Row(
                    children: [
                      Expanded(
                          child: _dateTimePicker(
                        icon: Icons.calendar_month,
                        value: controller.formattedDate.toString(),
                        onTap: controller.pickDate,
                      )),
                      AppSpacing.w12,
                      Expanded(
                          child: _dateTimePicker(
                        icon: Icons.access_time,
                        value: controller.formattedTime.toString(),
                        onTap: controller.pickDate,
                      )),
                    ],
                  ),
                  AppSpacing.h16,

                  // ─── Find Button ───
                  AppButton(
                    text: AppStrings.find,
                    onPressed: controller.applyRideFilter,
                  ),
                  AppSpacing.h16,

                  // ─── Available rides ───
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        AppStrings.availableRides,
                        style: AppTextStyles.blackSize16Medium
                            .copyWith(fontSize: 20.sp),
                      ),
                      IconButton(
                        onPressed: controller.refreshRides,
                        icon: const Icon(Icons.refresh),
                      ),
                    ],
                  ),
                  AppSpacing.h12,

                  // ─── Ride List / Loader / No Data ───
                  controller.isLoading.value
                      ? Padding(
                          padding: EdgeInsets.symmetric(vertical: 30.h),
                          child: CommonLoader(),
                        )
                      : controller.filterRides.isEmpty
                          ? Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.airport_shuttle_rounded,
                                      size: 72, color: Colors.grey.shade400),
                                  AppSpacing.h16,
                                  Text(
                                    AppStrings.noRidesFound,
                                    style: AppTextStyles.blackSize16Medium,
                                  ),
                                  AppSpacing.h8,
                                  Text(
                                    AppStrings.noRidesSubTitle,
                                    style: AppTextStyles.greySize14Regular,
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            )
                          : ListView.builder(
                              shrinkWrap: true,
                              physics: NeverScrollableScrollPhysics(),
                              itemCount: controller.filterRides.length,
                              itemBuilder: (context, index) =>
                                  rideListTile(controller.filterRides[index]),
                            ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  // ─── Helper Widget for Date & Time box ───
  Widget _dateTimePicker({
    required IconData icon,
    required String value,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.lightGrey, width: 1.w),
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: Row(
          children: [
            Icon(icon, size: 24.sp),
            AppSpacing.w12,
            Text(value, style: AppTextStyles.blackSize16Medium),
          ],
        ),
      ),
    );
  }
}
