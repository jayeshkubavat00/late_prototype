import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:inter_city_mob/core/constants/app_spacing.dart';
import 'package:inter_city_mob/shared/theme/app_colors.dart';
import 'package:inter_city_mob/shared/theme/app_button.dart';
import 'package:inter_city_mob/shared/theme/app_text_styles.dart';
import '../../../core/constants/app_strings.dart';
import '../../../shared/theme/app_assets.dart';

class DriverIntercityScreen extends StatelessWidget {
  const DriverIntercityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // icon
                Center(
                  child: CircleAvatar(
                    backgroundImage: AssetImage(AppAssets.icLogo),
                    radius: 50.r,
                  ),
                ),
                AppSpacing.h16,
                _buildHeader(),
                AppSpacing.h16,
                AppButton(
                  text: AppStrings.startDriving,
                  onPressed: () => Get.back(),
                  borderRadius: 20.r,
                ),
                AppSpacing.h16,
                _buildCurrentRideSection(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Header Section
  Widget _buildHeader() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            AppStrings.appNameUpperLetter,
            style: AppTextStyles.blackSize32SemiBold.copyWith(
              color: AppColors.primary,
            ),
            textAlign: TextAlign.center,
          ),
          Text(
            AppStrings.driveWithInterCity,
            style: AppTextStyles.blackSize32SemiBold,
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 5.h),
          AppSpacing.h2,
          Text(
            AppStrings.bookRideTagline,
            style: AppTextStyles.blackSize16Regular.copyWith(
              color: Colors.grey.withValues(alpha: 0.90),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  /// Current Ride Section
  Widget _buildCurrentRideSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          AppStrings.currentRide,
          style: AppTextStyles.blackSize16Medium.copyWith(fontSize: 20.sp),
        ),
        AppSpacing.h12,
        _buildRideRow(
          title: AppStrings.downtown,
          price: "\$12.00",
        ),
        AppSpacing.h12,
        _buildRideRow(
          title: AppStrings.centralPark,
        ),
      ],
    );
  }

  /// Ride Row with optional price
  Widget _buildRideRow({required String title, String? price}) {
    return Row(
      children: [
        Icon(Icons.location_on_rounded, size: 25.sp),
        AppSpacing.w8,
        Expanded(
          child: Text(title, style: AppTextStyles.blackSize16Regular),
        ),
        if (price != null)
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(5.r),
            ),
            child: Text(
              price,
              style: AppTextStyles.blackSize16Medium.copyWith(
                fontSize: 12.sp,
                color: AppColors.background,
              ),
            ),
          ),
      ],
    );
  }
}
