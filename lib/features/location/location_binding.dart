import 'package:get/get.dart';
import 'location_controller.dart';

class LocationBinding extends Bindings {
  @override
  void dependencies() {
    // Lazy put ensures it's created only when needed
    Get.lazyPut<LocationController>(() => LocationController());
  }
}
