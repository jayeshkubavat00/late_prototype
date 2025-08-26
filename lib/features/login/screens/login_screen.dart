import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:inter_city_mob/core/constants/app_strings.dart';
import 'package:inter_city_mob/shared/theme/app_assets.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../shared/theme/app_button.dart';
import '../../../shared/theme/app_colors.dart';
import '../../../shared/theme/app_text_styles.dart';
import '../../../shared/theme/app_textformfield.dart';
import '../controllers/login_controller.dart';

class LoginScreen extends GetView<LoginController> {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h),
            child: Form(
              key: controller.formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // icon
                  CircleAvatar(
                    backgroundImage: AssetImage(AppAssets.icLogo),
                    radius: 50.r,
                  ),
                  AppSpacing.h16,
                  // Title
                  Text(
                    AppStrings.loginTitle,
                    style: AppTextStyles.blackSize32SemiBold,
                    textAlign: TextAlign.center,
                  ),
                  AppSpacing.h4,

                  // Subtitle
                  Text(
                    AppStrings.loginSubtitle,
                    style: AppTextStyles.blackSize18Regular,
                    textAlign: TextAlign.center,
                  ),
                  AppSpacing.h60,
                  // Email Field
                  appTextFormField(
                    hint: AppStrings.email,
                    controller: controller.emailController,
                    keyboardType: TextInputType.emailAddress,
                    validator: controller.validateEmail,
                  ),
                  AppSpacing.h24,
                  // Password Field
                  Obx(() => appTextFormField(
                        hint: AppStrings.password,
                        controller: controller.passwordController,
                        obscureText: controller.obscurePassword,
                        validator: controller.validatePassword,
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => controller.login(),
                        suffixIcon: IconButton(
                          icon: Icon(
                            controller.obscurePassword
                                ? Icons.visibility_off
                                : Icons.visibility,
                            size: 18.sp,
                            color: AppColors.onBackground,
                          ),
                          onPressed: controller.togglePasswordVisibility,
                        ),
                      )),
                  AppSpacing.h16,
                  // Forgot password
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton(
                      onPressed: controller.forgotPassword,
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(AppStrings.forgotPassword,
                          style: AppTextStyles.primarySize14Medium),
                    ),
                  ),
                  AppSpacing.h16, AppSpacing.h16,
                  // Login Button
                  Obx(() {
                    return AppButton(
                      text: AppStrings.login,
                      isLoading: controller.isLoading,
                      onPressed: () async => controller.login(),
                    );
                  }),
                  AppSpacing.h12,
                  Text("Or",
                      style: AppTextStyles.blackSize16Medium
                          .copyWith(fontSize: 12.sp)),
                  SizedBox(height: 10.h),
                  Obx(() {
                    return AppButton(
                      text: AppStrings.continueWithGoogle,
                      isLoading: controller.isLoadingWithGoogle.value,
                      onPressed: () async => controller.continueWithGoogle(),
                    );
                  }),
                  AppSpacing.h20,
                  // Sign up section
                  Text(AppStrings.noAccount,
                      style: AppTextStyles.blackSize16Regular),
                  AppSpacing.w4,
                  TextButton(
                    onPressed: controller.goToSignUp,
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.symmetric(horizontal: 4.w),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(AppStrings.signUp,
                        style: AppTextStyles.blackSize16Medium
                            .copyWith(color: AppColors.primary)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
// AIzaSyBd43BQxLk9LRE2-m4GgjGg0qBoFzVUlCc
