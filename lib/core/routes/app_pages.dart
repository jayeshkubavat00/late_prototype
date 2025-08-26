// lib/routes/app_pages.dart
import 'package:get/get.dart';
import 'package:inter_city_mob/features/dashboard/bindings/dashboard_binding.dart';
import 'package:inter_city_mob/features/dashboard/screens/dashboard_screen.dart';
import 'package:inter_city_mob/features/home/bindings/home_binding.dart';
import 'package:inter_city_mob/features/home/screens/book_ride_screen.dart';
import 'package:inter_city_mob/features/home/screens/home_screen.dart';
import 'package:inter_city_mob/features/location/location_screen.dart';
import 'package:inter_city_mob/features/myTrip/my_trip_screen.dart';
import 'package:inter_city_mob/features/signup/bindings/signup_binding.dart';
import 'package:inter_city_mob/features/signup/screens/signup_screen.dart';
import '../../features/createTrip/create_trip_binding.dart';
import '../../features/createTrip/create_trip_screen.dart';
import '../../features/home/screens/driver_intercity_screen.dart';
import '../../features/location/location_binding.dart';
import '../../features/login/bindings/login_binding.dart';
import '../../features/login/screens/login_screen.dart';
import '../../features/myTrip/my_trip_binding.dart';
import 'app_router.dart';

class AppPages {
  static final pages = [
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginScreen(),
      binding: LoginBinding(),
    ),
    GetPage(
      name: AppRoutes.signup,
      page: () => const SignUpScreen(),
      binding: SignUpBinding(),
    ),
    GetPage(
      name: AppRoutes.home,
      page: () => const HomeScreen(),
      binding: HomeBinding(),
    ),
    GetPage(
      name: AppRoutes.dashboard,
      page: () => const DashboardScreen(),
      binding: DashboardBinding(),
    ),
    GetPage(
      name: AppRoutes.driverInterCity,
      page: () => const DriverIntercityScreen(),
      // binding: HomeBinding(),
    ),
    GetPage(
      name: AppRoutes.bookRide,
      page: () => const BookRideScreen(),
      // binding: HomeBinding(),
    ),
    GetPage(
      name: AppRoutes.location,
      page: () => LocationScreen(),
      binding: LocationBinding(),
    ),

    GetPage(
      name: AppRoutes.createTrip,
      page: () => CreateTripScreen(),
      binding: TripBinding(),
    ),

    GetPage(
      name: AppRoutes.myTrip,
      page: () => MyTripScreen(),
      binding: MyTripBinding(),
    ),
    // GetPage(
    //   name: AppRoutes.home,
    //   page: () => const HomeScreen(),
    //   binding: HomeBinding(),
    // ),
  ];
}
