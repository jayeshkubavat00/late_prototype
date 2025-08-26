import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:inter_city_mob/shared/theme/app_colors.dart';
import '../controllers/dashboard_controller.dart';

class DashboardScreen extends GetView<DashboardController> {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Scaffold(
        body: IndexedStack(
          index: controller.currentIndex.value,
          children: controller.screens,
        ),
        bottomNavigationBar: Padding(
          padding: EdgeInsets.all(5.sp),
          child: NavigationBar(
            height: 65.h,
            backgroundColor: AppColors.background,
            elevation: 0,
            selectedIndex: controller.currentIndex.value,
            onDestinationSelected: (index) => controller.changeIndex(index),
            labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
            indicatorColor: AppColors.primary.withValues(alpha: 0.1),
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home, color: AppColors.primary),
                label: "Passenger Trip",
              ),
              NavigationDestination(
                icon: Icon(Icons.directions_car_outlined),
                selectedIcon:
                    Icon(Icons.directions_car, color: AppColors.primary),
                label: "As A Driver Trips",
              ),
              NavigationDestination(
                icon: Icon(Icons.map_outlined),
                selectedIcon: Icon(Icons.map, color: AppColors.primary),
                label: "My Booking",
              ),
              NavigationDestination(
                icon: Icon(Icons.person_outline),
                selectedIcon: Icon(Icons.person, color: AppColors.primary),
                label: "Profile",
              ),
            ],
          ),
        ),
      ),
    );
  }
}
