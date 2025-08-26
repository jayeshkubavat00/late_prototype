import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../shared/theme/app_button.dart';
import '../../shared/theme/app_colors.dart';
import '../../shared/theme/app_text_styles.dart';
import '../../core/constants/app_spacing.dart';
import 'start_trip_controller.dart';

class StartTripScreen extends StatelessWidget {
  final String tripId;
  const StartTripScreen({super.key, required this.tripId});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(StartTripController(tripId: tripId));

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              child: Row(
                children: [
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        IconButton(
                            onPressed: () => Get.back(),
                            icon: Icon(Icons.arrow_back_ios_new_rounded)),
                        Text("Start Trip",
                            style: AppTextStyles.blackSize32SemiBold
                                .copyWith(fontSize: 20.sp)),
                      ],
                    ),
                  ),
                  AppSpacing.w24,
                  IconButton(
                    onPressed: controller.fitMarkersInCamera,
                    icon: const Icon(Icons.fit_screen),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!controller.hasTrip.value) {
                  return const Center(child: Text("No trip found"));
                }
                final trip = controller.ongoingTrip.value!;
                return Stack(
                  children: [
                    GoogleMap(
                      initialCameraPosition: CameraPosition(
                          target: LatLng(trip.fromLat, trip.fromLong),
                          zoom: 12),
                      markers: controller.markers,
                      polylines: controller.polylines,
                      myLocationEnabled: true,
                      onMapCreated: controller.setMapController,
                    ),
                    Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      child: Obx(() => _tripInfoCard(controller)),
                    ),
                  ],
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tripInfoCard(StartTripController controller) {
    final trip = controller.ongoingTrip.value!;
    return GestureDetector(
      onTap: controller.toggleExpanded,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, -2))
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                    child: Text("${trip.from} → ${trip.to}",
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16))),
                Icon(controller.isExpanded.value
                    ? Icons.expand_less
                    : Icons.expand_more),
              ],
            ),
            if (controller.isExpanded.value) ...[
              AppSpacing.h12,
              Row(
                children: [
                  _infoChip(
                      Icons.event_seat, "Seats: ${trip.seats}", Colors.blue),
                  AppSpacing.w12,
                  _infoChip(Icons.currency_rupee, "Price: ${trip.price}",
                      Colors.green),
                ],
              ),
              AppSpacing.h12,
              SizedBox(
                width: double.infinity,
                child: AppButton(
                    text: trip.status == "started"
                        ? "Trip Started"
                        : "Start Trip",
                    backgroundColor:
                        trip.status == "started" ? Colors.green : null,
                    onPressed: () async {
                      trip.status == "started" ? null : controller.startTrip();
                    }),
              ),
              if (trip.status == "started") AppSpacing.h8,
              if (trip.status == "started")
                SizedBox(
                  width: double.infinity,
                  child: AppButton(
                    text: "End Trip",
                    backgroundColor: Colors.red,
                    onPressed: () async => controller.endTrip(),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _infoChip(IconData icon, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 4),
          Text(text,
              style: TextStyle(
                  color: color, fontSize: 12.sp, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}
