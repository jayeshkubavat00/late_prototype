import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:inter_city_mob/core/routes/app_router.dart';
import 'package:inter_city_mob/core/utils/app_snackbar.dart';
import 'package:inter_city_mob/core/utils/validators.dart';

import '../../../core/services/app_auth_service.dart';

class SignupController extends GetxController {
  final fullNameController = TextEditingController();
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
    fullNameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }

  void togglePasswordVisibility() => obscurePassword = !obscurePassword;
  void toggleRememberMe() => rememberMe = !rememberMe;

  String? validateFullName(String? value) =>
      value == null || value.trim().isEmpty
          ? 'Please enter your full name'
          : null;
  String? validateEmail(String? value) => Validators.validateEmail(value);
  String? validatePassword(String? value) => Validators.validatePassword(value);

  Future<void> createAccount() async {
    if (!formKey.currentState!.validate()) {
      AppSnackbar.failure('Please check your input and try again');
      return;
    }

    try {
      isLoading = true;
      await Future.delayed(const Duration(milliseconds: 800)); // simulate API

      // Save user in in-memory service
      authService.createAccount(
        fullName: fullNameController.text.trim(),
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      AppSnackbar.success('Account created successfully!');
      clearForm();
      Get.offAllNamed(AppRoutes.login);
    } catch (e) {
      AppSnackbar.failure('Something went wrong. Please try again.');
    } finally {
      isLoading = false;
    }
  }

  void forgotPassword() {
    AppSnackbar.info('Forgot password functionality will be implemented soon');
  }

  void goToLogin() {
    Get.offAllNamed(AppRoutes.login);
  }

  void clearForm() {
    fullNameController.clear();
    emailController.clear();
    passwordController.clear();
    obscurePassword = true;
    rememberMe = false;
  }
}
