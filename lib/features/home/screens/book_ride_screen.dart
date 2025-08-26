import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:inter_city_mob/core/constants/app_spacing.dart';
import 'package:inter_city_mob/shared/theme/app_button.dart';
import 'package:inter_city_mob/shared/theme/app_text_styles.dart';
import '../../../core/constants/app_strings.dart';
import '../../../shared/theme/app_assets.dart';

class BookRideScreen extends StatelessWidget {
  const BookRideScreen({super.key});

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
                Center(child: _buildHeader()),
                AppSpacing.h16,
                AppButton(
                  text: AppStrings.bookRide,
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
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          AppStrings.bookRide,
          style: AppTextStyles.blackSize32SemiBold,
          textAlign: TextAlign.center,
        ),
        AppSpacing.h2,
        Text(
          AppStrings.bookRideSubtitle,
          style: AppTextStyles.blackSize16Medium.copyWith(
              fontSize: 18.sp, color: Colors.grey.withValues(alpha: 0.90)),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  /// Current Ride Section
  Widget _buildCurrentRideSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.currentRide,
          style: AppTextStyles.blackSize16Medium.copyWith(fontSize: 20.sp),
        ),
        AppSpacing.h12,
        _buildRideRow(title: AppStrings.downtown),
        AppSpacing.h12,
        _buildRideRow(title: AppStrings.centralPark),
      ],
    );
  }

  /// Ride Row Widget (without price)
  Widget _buildRideRow({required String title}) {
    return Row(
      children: [
        Icon(Icons.location_on_rounded, size: 25.sp),
        AppSpacing.w8,
        Expanded(
          child: Text(title, style: AppTextStyles.blackSize16Regular),
        ),
      ],
    );
  }
}
