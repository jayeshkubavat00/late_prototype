import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:inter_city_mob/shared/theme/app_colors.dart';

import '../theme/app_text_styles.dart';

AppBar customAppbar(String title) {
  return AppBar(
    backgroundColor: AppColors.background,
    automaticallyImplyLeading: false,
    elevation: 0,
    title: Text(title,
        style: AppTextStyles.blackSize16Medium.copyWith(fontSize: 20.sp)),
    leading: IconButton(
        onPressed: () => Get.back(),
        icon: Icon(Icons.arrow_back_ios_new_rounded, size: 24.sp)),
  );
}
