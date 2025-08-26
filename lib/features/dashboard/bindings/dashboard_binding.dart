import 'package:get/get.dart';
import 'package:inter_city_mob/features/home/controllers/home_controller.dart';
import 'package:inter_city_mob/features/myBookingTrips/my_booking_trip_controller.dart';
import 'package:inter_city_mob/features/myTrip/my_trip_controller.dart';
import 'package:inter_city_mob/features/profile/profile_controller.dart';
import '../controllers/dashboard_controller.dart';

class DashboardBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<DashboardController>(() => DashboardController());
    Get.lazyPut<HomeController>(() => HomeController());
    // Get.lazyPut<PeoplesController>(() => PeoplesController());
    Get.lazyPut<MyTripsController>(() => MyTripsController());
    // Get.lazyPut<MapController>(() => MapController());
    // Get.lazyPut<StartTripController>(() => StartTripController());
    Get.lazyPut<MyBookingsController>(() => MyBookingsController());
    Get.lazyPut<ProfileController>(() => ProfileController());
  }
}
