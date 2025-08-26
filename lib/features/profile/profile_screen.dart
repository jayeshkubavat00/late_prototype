import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:inter_city_mob/core/constants/app_spacing.dart';
import 'package:inter_city_mob/core/routes/app_router.dart';
import 'package:inter_city_mob/core/services/app_auth_service.dart';
import 'package:inter_city_mob/shared/theme/app_colors.dart';
import 'package:inter_city_mob/shared/theme/app_loader.dart';
import 'package:inter_city_mob/shared/theme/app_text_styles.dart';
import '../../core/constants/app_strings.dart';
import 'profile_controller.dart';
import 'profile_tile_widget.dart';

class ProfileScreen extends GetView<ProfileController> {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value) {
            return const CommonLoader();
          }

          var user = controller.userData;

          return SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// Custom App Bar Row
                Padding(
                  padding:
                      EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                  child: Text(
                    AppStrings.profile,
                    style: AppTextStyles.blackSize32SemiBold
                        .copyWith(fontSize: 20.sp),
                  ),
                ),

                AppSpacing.h16,
                // ✅ Profile Card
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.all(16),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.3),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 45.r,
                        backgroundColor: Colors.white,
                        backgroundImage: user["profilePic"] != null
                            ? NetworkImage(user["profilePic"])
                            : null,
                        child: user["profilePic"] == null
                            ? Icon(Icons.person,
                                size: 45.sp, color: Colors.grey)
                            : null,
                      ),
                      AppSpacing.h12,
                      Text(
                        user["name"] ??
                            FirebaseAuth.instance.currentUser!.displayName
                                .toString(),
                        style: TextStyle(
                            fontSize: 22.sp,
                            fontWeight: FontWeight.bold,
                            color: Colors.white),
                      ),
                      Text(
                        user["email"] ?? "",
                        style: const TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                ),

                AppSpacing.h20,

                // ✅ Bottom Tiles

                ProfileTile(
                  title: AppStrings.logout,
                  onTap: () {
                    AppAuthService.signOut().whenComplete(() {
                      Get.offAllNamed(AppRoutes.login);
                    });
                  },
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}
