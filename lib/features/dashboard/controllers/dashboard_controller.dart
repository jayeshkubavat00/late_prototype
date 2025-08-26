import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:inter_city_mob/features/home/screens/home_screen.dart';
import 'package:inter_city_mob/features/myBookingTrips/my_booking_trip_screen.dart';
import 'package:inter_city_mob/features/myTrip/my_trip_screen.dart';
import 'package:inter_city_mob/features/profile/profile_screen.dart';

class DashboardController extends GetxController {
  var currentIndex = 0.obs;

  final List<Widget> screens = [
    const HomeScreen(),
    // const PeoplesScreen(),
    MyTripScreen(),
    // const MapScreen(),
    // StartTripScreen(),
    MyBookingsScreen(),
    const ProfileScreen(),
  ];

  void changeIndex(int index) {
    currentIndex.value = index;
  }
}
