import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:inter_city_mob/core/constants/app_spacing.dart';
import 'package:inter_city_mob/shared/theme/app_text_styles.dart';

import '../../../core/constants/app_strings.dart';
import '../../../shared/theme/app_textformfield.dart';
import '../controllers/home_controller.dart';

class ToScreen extends GetView<HomeController> {
  const ToScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 24.h, horizontal: 24.w),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            highlightColor: Colors.transparent,
            splashColor: Colors.transparent,
            onTap: () => controller.toggleTo(),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Icon(Icons.arrow_back_ios_new_rounded, size: 24.sp),
                AppSpacing.w12,
                Text(AppStrings.searchTo,
                    style: AppTextStyles.blackSize16Medium)
              ],
            ),
          ),
          AppSpacing.h16,
          // Search bar
          appTextFormField(
            hint: AppStrings.to,
            onChanged: (val) => controller.searchRidesByTo(val.toString()),
            controller: controller.toController,
            prefixIcon: Icon(Icons.location_city_rounded),
            keyboardType: TextInputType.text,
          ),
          SizedBox(height: 16),

          // Filtered ride list
          Expanded(
            child: Obx(() {
              final rides = controller.filterToRides;
              return rides.isEmpty
                  ? Center(child: Text(AppStrings.noRidesFound))
                  : ListView.builder(
                      itemCount: rides.length,
                      itemBuilder: (context, index) {
                        return InkWell(
                          splashColor: Colors.transparent,
                          highlightColor: Colors.transparent,
                          onTap: () =>
                              controller.addTo(rides[index].to.toString()),
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 10.h),
                            child: Expanded(
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Icon(Icons.location_city_rounded,
                                      size: 24.sp),
                                  AppSpacing.w24,
                                  Expanded(
                                    child: Text(
                                      rides[index].to.toString(),
                                      style: AppTextStyles.blackSize16Regular,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    );
            }),
          )
        ],
      ),
    );
  }
}
