import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:inter_city_mob/core/constants/app_strings.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../shared/theme/app_assets.dart';
import '../../../shared/theme/app_button.dart';
import '../../../shared/theme/app_colors.dart';
import '../../../shared/theme/app_text_styles.dart';
import '../../../shared/theme/app_textformfield.dart';
import '../controllers/signup_controller.dart';

class SignUpScreen extends GetView<SignupController> {
  const SignUpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
                    AppStrings.signUpTitle,
                    style: AppTextStyles.blackSize32SemiBold,
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 20.h),
                  // Full-Name Field
                  appTextFormField(
                    hint: AppStrings.enterFullName,
                    controller: controller.fullNameController,
                    keyboardType: TextInputType.emailAddress,
                  ),
                  SizedBox(height: 20.h),

                  // Email Field
                  appTextFormField(
                    hint: AppStrings.enterEmail,
                    controller: controller.emailController,
                    keyboardType: TextInputType.emailAddress,
                    validator: controller.validateEmail,
                  ),
                  SizedBox(height: 20.h),

                  // Password Field
                  Obx(() => appTextFormField(
                        hint: AppStrings.enterPassword,
                        controller: controller.passwordController,
                        obscureText: controller.obscurePassword,
                        validator: controller.validatePassword,
                        textInputAction: TextInputAction.done,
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

                  SizedBox(height: 30.h),

                  // Login Button

                  Obx(() {
                    return AppButton(
                      text: AppStrings.signUp,
                      isLoading: controller.isLoading,
                      onPressed: () async => controller.createAccount(),
                    );
                  }),
                  SizedBox(height: 20.h),

                  // Sign up section
                  Text(AppStrings.alreadyHaveAccount,
                      style: AppTextStyles.blackSize16Regular),
                  SizedBox(height: 2.h),
                  TextButton(
                    onPressed: controller.goToLogin,
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.symmetric(horizontal: 4.w),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ).copyWith(
                      overlayColor: WidgetStateProperty.all(Colors.transparent),
                    ),
                    child: Text(
                      AppStrings.login,
                      style: AppTextStyles.blackSize16Medium.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
