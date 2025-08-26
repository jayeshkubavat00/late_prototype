// lib/core/utils/app_snackbar.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AppSnackbar {
  static void show({
    required String title,
    required String message,
    required Color backgroundColor,
    required Color textColor,
    SnackPosition position = SnackPosition.TOP, // Always at the top
  }) {
    Get.snackbar(
      title,
      message,
      snackPosition: position,
      backgroundColor: backgroundColor,
      colorText: textColor,
      margin: const EdgeInsets.all(16),
      duration: const Duration(seconds: 3),
    );
  }

  static void success(String message) {
    show(
      title: 'Success',
      message: message,
      backgroundColor: Colors.green,
      textColor: Colors.white,
    );
  }

  static void failure(String message) {
    show(
      title: 'Error',
      message: message,
      backgroundColor: Colors.red,
      textColor: Colors.white,
    );
  }

  static void info(String message) {
    show(
      title: 'Info',
      message: message,
      backgroundColor: Colors.blue,
      textColor: Colors.white,
    );
  }
}
