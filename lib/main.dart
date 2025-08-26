import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'app.dart';
import 'core/services/app_auth_service.dart';
import 'firebase_options.dart';
import 'shared/theme/app_colors.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Initialize your existing auth service
  Get.lazyPut<AppAuthService>(() => AppAuthService(), fenix: true);
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // System UI styling
  SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
    systemNavigationBarColor: AppColors.background,
    systemNavigationBarIconBrightness: Brightness.light,
    systemNavigationBarDividerColor: AppColors.background,
    systemNavigationBarContrastEnforced: true,
    statusBarIconBrightness: Brightness.dark,
    statusBarColor: AppColors.background,
    statusBarBrightness: Brightness.dark,
  ));

  runApp(const LateApp());
}
