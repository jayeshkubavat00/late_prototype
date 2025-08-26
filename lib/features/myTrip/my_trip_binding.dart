import 'package:get/get.dart';

import 'my_trip_controller.dart';

class MyTripBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<MyTripsController>(() => MyTripsController());
  }
}
