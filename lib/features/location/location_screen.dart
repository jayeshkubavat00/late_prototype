import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'location_controller.dart';

class LocationScreen extends GetView<LocationController> {
  const LocationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Live Location Streaming")),
      body: Center(
        child: Obx(() {
          final position = controller.currentPosition.value;
          if (position == null) {
            return const Text("Waiting for location...");
          }
          return Text(
            "Lat: ${position.latitude}\nLng: ${position.longitude}",
            style: const TextStyle(fontSize: 20),
            textAlign: TextAlign.center,
          );
        }),
      ),
      floatingActionButton: Obx(() {
        return FloatingActionButton(
          onPressed: controller.toggleStreaming,
          child: Icon(
            controller.isStreaming.value ? Icons.pause : Icons.play_arrow,
          ),
        );
      }),
    );
  }
}
