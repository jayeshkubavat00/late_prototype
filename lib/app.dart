import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:inter_city_mob/core/routes/app_pages.dart';
import 'package:inter_city_mob/core/routes/app_router.dart';
import 'package:inter_city_mob/shared/theme/app_colors.dart';
import 'core/constants/app_constants.dart';

class LateApp extends StatelessWidget {
  const LateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Check if device width is <= 600 (usually mobile breakpoint)
        final bool isMobile = constraints.maxWidth < 600;

        // Design size based on device type
        final Size designSize = isMobile
            ? const Size(375, 812) // Standard iPhone X-like screen
            : Size(constraints.maxWidth, constraints.maxHeight);

        return ScreenUtilInit(
          designSize: designSize,
          minTextAdapt: true,
          splitScreenMode: true,
          builder: (_, __) {
            return GetMaterialApp(
              title: AppConstants.appName,
              debugShowCheckedModeBanner: false,
              initialRoute: FirebaseAuth.instance.currentUser != null
                  ? AppRoutes.dashboard
                  : AppRoutes.login,
              theme: ThemeData(
                scaffoldBackgroundColor: AppColors.background,
              ),
              transitionDuration: const Duration(milliseconds: 300),
              defaultTransition: Transition.fadeIn,
              getPages: AppPages.pages,
            );
          },
        );
      },
    );
  }
}
