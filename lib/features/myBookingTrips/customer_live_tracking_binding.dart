import 'package:get/get.dart';
import 'customer_live_tracking_screen.dart';

class CustomerLiveTrackingBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CustomerLiveTrackingController>(
        () => CustomerLiveTrackingController());
  }
}
