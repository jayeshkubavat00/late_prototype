import 'dart:async';

import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../../../core/services/app_auth_service.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../core/routes/app_router.dart';
import '../../../core/utils/validators.dart';

class LoginController extends GetxController {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final formKey = GlobalKey<FormState>();

  final _isLoading = false.obs;
  final _obscurePassword = true.obs;
  final _rememberMe = false.obs;

  bool get isLoading => _isLoading.value;
  bool get obscurePassword => _obscurePassword.value;
  bool get rememberMe => _rememberMe.value;

  set isLoading(bool value) => _isLoading.value = value;
  set obscurePassword(bool value) => _obscurePassword.value = value;
  set rememberMe(bool value) => _rememberMe.value = value;

  final AppAuthService authService = Get.find<AppAuthService>();

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }

  void togglePasswordVisibility() => obscurePassword = !obscurePassword;
  void toggleRememberMe() => rememberMe = !rememberMe;

  String? validateEmail(String? value) => Validators.validateEmail(value);
  String? validatePassword(String? value) => Validators.validatePassword(value);

  /// LOGIN without SharedPreferences
  Future<void> login() async {
    if (!formKey.currentState!.validate()) {
      AppSnackbar.failure('Please check your input and try again');
      return;
    }

    try {
      isLoading = true;
      await Future.delayed(
          const Duration(milliseconds: 500)); // simulate loading

      final email = emailController.text.trim();
      final password = passwordController.text.trim();

      final success = authService.login(email, password);

      if (success) {
        AppSnackbar.success('Login successful!');
        Get.offAllNamed(AppRoutes.dashboard);
        clearForm();
      } else {
        AppSnackbar.failure('Invalid email or password');
      }
    } catch (e) {
      AppSnackbar.failure('Something went wrong. Please try again.');
    } finally {
      isLoading = false;
    }
  }

  void forgotPassword() {
    AppSnackbar.info('Forgot password functionality will be implemented soon');
  }

  void goToSignUp() => Get.offAllNamed(AppRoutes.signup);

  void clearForm() {
    emailController.clear();
    passwordController.clear();
    obscurePassword = true;
    rememberMe = false;
  }

  //Login with google
  RxBool isLoadingWithGoogle = false.obs;

  Future<void> continueWithGoogle() async {
    isLoadingWithGoogle.value = true;
    update();
    await authService.signInWithGoogle().then(
      (value) {
        if (value != null) {
          isLoadingWithGoogle.value = false;
          update();
          Get.offAllNamed(AppRoutes.dashboard);
        }
      },
    );
  }
}
