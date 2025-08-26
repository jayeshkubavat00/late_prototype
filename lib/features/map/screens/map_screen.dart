// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:get/get.dart';
// import 'package:google_maps_flutter/google_maps_flutter.dart';
// import 'package:inter_city_mob/features/map/controllers/map_controller.dart';
// import 'package:inter_city_mob/shared/theme/app_colors.dart';
// import '../../../shared/theme/app_textformfield.dart';

// /// Enhanced MapScreen with smooth animations and responsive UI
// class MapScreen extends GetView<MapController> {
//   const MapScreen({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: _buildAppBar(),
//       body: Obx(() => _buildBody()),
//       floatingActionButton: _buildFloatingActionButtons(),
//       floatingActionButtonLocation: FloatingActionButtonLocation.startFloat,
//     );
//   }

//   /// Build app bar with search and location actions
//   PreferredSizeWidget _buildAppBar() {
//     return AppBar(
//       backgroundColor: AppColors.background,
//       excludeHeaderSemantics: false,
//       scrolledUnderElevation: 0,
//       title: const Text("Map"),
//       elevation: 0,
//       actions: [
//         // Search toggle button
//         Obx(() => IconButton(
//               icon: Icon(
//                 controller.isSearchWidgetVisible
//                     ? Icons.map_outlined
//                     : Icons.search,
//               ),
//               onPressed: controller.toggleSearchWidget,
//               tooltip: controller.isSearchWidgetVisible
//                   ? 'Show Map'
//                   : 'Search Places',
//             )),

//         // Current location button
//         IconButton(
//           icon: const Icon(Icons.my_location),
//           onPressed: controller.goToCurrentLocation,
//           tooltip: 'Go to Current Location',
//         ),

//         // Clear route button (shown when route exists)
//         Obx(() => controller.polylines.isNotEmpty
//             ? IconButton(
//                 icon: const Icon(Icons.clear_all),
//                 onPressed: controller.clearRoute,
//                 tooltip: 'Clear Route',
//               )
//             : const SizedBox.shrink()),
//       ],
//     );
//   }

//   /// Build main body with conditional rendering
//   Widget _buildBody() {
//     return AnimatedSwitcher(
//       duration: const Duration(milliseconds: 300),
//       transitionBuilder: (Widget child, Animation<double> animation) {
//         return FadeTransition(
//           opacity: animation,
//           child: SlideTransition(
//             position: Tween<Offset>(
//               begin: const Offset(0.0, 0.1),
//               end: Offset.zero,
//             ).animate(animation),
//             child: child,
//           ),
//         );
//       },
//       child: controller.isSearchWidgetVisible
//           ? _buildSearchWidget()
//           : _buildMapWidget(),
//     );
//   }

//   /// Build Google Maps widget with live location integration
//   Widget _buildMapWidget() {
//     return Stack(
//       key: const ValueKey('map'),
//       children: [
//         // Google Map
//         GoogleMap(
//           initialCameraPosition: CameraPosition(
//             target: controller.mapCenter,
//             zoom: 12,
//           ),
//           onMapCreated: controller.onMapCreated,
//           myLocationEnabled: false, // We handle user location manually
//           myLocationButtonEnabled: false, // Custom location button
//           mapToolbarEnabled: false,
//           compassEnabled: true,
//           trafficEnabled:
//               false, // Can be enabled for future traffic integration
//           buildingsEnabled: true,
//           indoorViewEnabled: true,

//           markers: controller.markers,
//           polylines: controller.polylines,
//           onTap: (LatLng position) {
//             // Hide any error messages when user interacts with map
//             if (controller.hasError) {
//               // Could add functionality to place marker on tap in future
//             }
//           },
//         ),

//         // Loading indicator for route calculation
//         if (controller.isLoadingRoute)
//           _buildLoadingOverlay('Calculating route...'),

//         // Error message overlay
//         if (controller.hasError) _buildErrorOverlay(controller.errorMessage),

//         // Location info card (shows current and selected locations)
//         _buildLocationInfoCard(),
//       ],
//     );
//   }

//   /// Build search widget with results list
//   Widget _buildSearchWidget() {
//     return Container(
//       key: const ValueKey('search'),
//       padding: EdgeInsets.all(16.sp),
//       child: Column(
//         children: [
//           // Search input field
//           _buildSearchField(),

//           SizedBox(height: 16.h),

//           // Search results or loading/empty states
//           Expanded(
//             child: _buildSearchResults(),
//           ),
//         ],
//       ),
//     );
//   }

//   /// Build search input field with loading indicator
//   Widget _buildSearchField() {
//     return appTextFormField(
//       hint: "Search for places, addresses, landmarks...",
//       textInputAction: TextInputAction.search,
//       controller: controller.searchController,
//       suffixIcon: Padding(
//         padding: EdgeInsets.all(8.sp),
//         child: Obx(
//           () => controller.isSearching
//               ? SizedBox(
//                   height: 20.h,
//                   width: 20.w,
//                   child: const CircularProgressIndicator(
//                     strokeWidth: 2,
//                     valueColor:
//                         AlwaysStoppedAnimation<Color>(AppColors.primary),
//                   ),
//                 )
//               : InkWell(
//                   splashColor: Colors.transparent,
//                   highlightColor: Colors.transparent,
//                   onTap: () {
//                     final query = controller.searchController.text.trim();
//                     if (query.isNotEmpty) {
//                       // Trigger search manually if needed
//                       FocusScope.of(Get.context!).unfocus();
//                     }
//                   },
//                   child: Container(
//                     height: 32.h,
//                     width: 32.w,
//                     decoration: const BoxDecoration(
//                       color: AppColors.primary,
//                       shape: BoxShape.circle,
//                     ),
//                     child: const Icon(
//                       Icons.search_rounded,
//                       color: AppColors.background,
//                       size: 18,
//                     ),
//                   ),
//                 ),
//         ),
//       ),
//     );
//   }

//   /// Build search results list with different states
//   Widget _buildSearchResults() {
//     return Obx(() {
//       // Loading state
//       if (controller.isSearching) {
//         return _buildLoadingState('Searching places...');
//       }

//       // Empty search state
//       if (controller.searchResults.isEmpty &&
//           controller.searchController.text.isNotEmpty) {
//         return _buildEmptyState(
//           'No places found',
//           'Try searching with different keywords',
//           Icons.location_off,
//         );
//       }

//       // Initial empty state
//       if (controller.searchResults.isEmpty) {
//         return _buildEmptyState(
//           'Search for places',
//           'Enter a place name, address, or landmark to find locations',
//           Icons.search,
//         );
//       }

//       // Results list
//       return _buildResultsList();
//     });
//   }

//   /// Build search results list
//   Widget _buildResultsList() {
//     return ListView.separated(
//       itemCount: controller.searchResults.length,
//       separatorBuilder: (context, index) => Divider(
//         height: 1,
//         color: Colors.grey.shade300,
//       ),
//       itemBuilder: (context, index) {
//         final place = controller.searchResults[index];
//         return _buildSearchResultTile(place);
//       },
//     );
//   }

//   /// Build individual search result tile
//   Widget _buildSearchResultTile(PlaceSearchResult place) {
//     return ListTile(
//       leading: CircleAvatar(
//         backgroundColor: AppColors.primary.withOpacity(0.1),
//         child: const Icon(
//           Icons.location_on,
//           color: AppColors.primary,
//           size: 20,
//         ),
//       ),
//       title: Text(
//         _getPlaceName(place.displayName),
//         style: TextStyle(
//           fontSize: 16.sp,
//           fontWeight: FontWeight.w500,
//         ),
//         maxLines: 1,
//         overflow: TextOverflow.ellipsis,
//       ),
//       subtitle: Text(
//         place.displayName,
//         style: TextStyle(
//           fontSize: 14.sp,
//           color: Colors.grey.shade600,
//         ),
//         maxLines: 2,
//         overflow: TextOverflow.ellipsis,
//       ),
//       trailing: const Icon(
//         Icons.arrow_forward_ios,
//         size: 16,
//         color: Colors.grey,
//       ),
//       onTap: () => controller.selectPlace(place),
//       contentPadding: EdgeInsets.symmetric(
//         horizontal: 16.w,
//         vertical: 8.h,
//       ),
//     );
//   }

//   /// Extract main place name from full display name
//   String _getPlaceName(String displayName) {
//     final parts = displayName.split(',');
//     return parts.isNotEmpty ? parts.first.trim() : displayName;
//   }

//   /// Build floating action buttons for map controls
//   Widget _buildFloatingActionButtons() {
//     return Obx(
//       () => controller.isSearchWidgetVisible
//           ? const SizedBox.shrink()
//           : Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 // Current location FAB
//                 FloatingActionButton(
//                   heroTag: "location_fab",
//                   mini: true,
//                   onPressed: controller.goToCurrentLocation,
//                   backgroundColor: AppColors.primary,
//                   child: const Icon(
//                     Icons.my_location,
//                     color: Colors.white,
//                   ),
//                 ),

//                 SizedBox(height: 8.h),

//                 // Clear route FAB (shown when route exists)
//                 if (controller.polylines.isNotEmpty)
//                   FloatingActionButton(
//                     heroTag: "clear_route_fab",
//                     mini: true,
//                     onPressed: controller.clearRoute,
//                     backgroundColor: Colors.red,
//                     child: const Icon(
//                       Icons.clear,
//                       color: Colors.white,
//                     ),
//                   ),
//               ],
//             ),
//     );
//   }

//   /// Build location info card showing current and selected locations
//   Widget _buildLocationInfoCard() {
//     return Positioned(
//       top: 16.h,
//       left: 16.w,
//       right: 16.w,
//       child: Obx(() {
//         final hasCurrentLocation = controller.currentUserLocation != null;
//         final hasSelectedLocation = controller.selectedLocation != null;

//         if (!hasCurrentLocation && !hasSelectedLocation) {
//           return const SizedBox.shrink();
//         }

//         return Container(
//           padding: EdgeInsets.all(12.sp),
//           decoration: BoxDecoration(
//             color: Colors.white,
//             borderRadius: BorderRadius.circular(8.r),
//             boxShadow: [
//               BoxShadow(
//                 color: Colors.black.withOpacity(0.1),
//                 blurRadius: 4,
//                 offset: const Offset(0, 2),
//               ),
//             ],
//           ),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               if (hasCurrentLocation)
//                 _buildLocationInfo(
//                   'Current Location',
//                   '${controller.currentUserLocation!.latitude.toStringAsFixed(4)}, '
//                       '${controller.currentUserLocation!.longitude.toStringAsFixed(4)}',
//                   Icons.my_location,
//                   Colors.blue,
//                 ),
//               if (hasCurrentLocation && hasSelectedLocation)
//                 Divider(height: 16.h),
//               if (hasSelectedLocation)
//                 _buildLocationInfo(
//                   'Destination',
//                   '${controller.selectedLocation!.latitude.toStringAsFixed(4)}, '
//                       '${controller.selectedLocation!.longitude.toStringAsFixed(4)}',
//                   Icons.location_on,
//                   Colors.red,
//                 ),
//             ],
//           ),
//         );
//       }),
//     );
//   }

//   /// Build individual location info row
//   Widget _buildLocationInfo(
//     String title,
//     String coordinates,
//     IconData icon,
//     Color color,
//   ) {
//     return Row(
//       children: [
//         Icon(icon, color: color, size: 16),
//         SizedBox(width: 8.w),
//         Expanded(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(
//                 title,
//                 style: TextStyle(
//                   fontSize: 12.sp,
//                   fontWeight: FontWeight.w500,
//                   color: Colors.grey.shade700,
//                 ),
//               ),
//               Text(
//                 coordinates,
//                 style: TextStyle(
//                   fontSize: 11.sp,
//                   color: Colors.grey.shade600,
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }

//   /// Build loading overlay for map operations
//   Widget _buildLoadingOverlay(String message) {
//     return Container(
//       color: Colors.black.withOpacity(0.3),
//       child: Center(
//         child: Container(
//           padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
//           decoration: BoxDecoration(
//             color: Colors.white,
//             borderRadius: BorderRadius.circular(8.r),
//           ),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               const CircularProgressIndicator(
//                 valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
//               ),
//               SizedBox(height: 16.h),
//               Text(
//                 message,
//                 style: TextStyle(
//                   fontSize: 14.sp,
//                   fontWeight: FontWeight.w500,
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   /// Build error overlay for map operations
//   Widget _buildErrorOverlay(String errorMessage) {
//     return Positioned(
//       top: 100.h,
//       left: 16.w,
//       right: 16.w,
//       child: Container(
//         padding: EdgeInsets.all(16.sp),
//         decoration: BoxDecoration(
//           color: Colors.red.shade50,
//           borderRadius: BorderRadius.circular(8.r),
//           border: Border.all(color: Colors.red.shade200),
//         ),
//         child: Row(
//           children: [
//             Icon(
//               Icons.error_outline,
//               color: Colors.red.shade600,
//               size: 20,
//             ),
//             SizedBox(width: 12.w),
//             Expanded(
//               child: Text(
//                 errorMessage,
//                 style: TextStyle(
//                   fontSize: 14.sp,
//                   color: Colors.red.shade700,
//                 ),
//               ),
//             ),
//             IconButton(
//               icon: const Icon(Icons.close, size: 18),
//               onPressed: () {
//                 // Clear error - this would need to be implemented in controller
//                 // controller.clearError();
//               },
//               color: Colors.red.shade600,
//               constraints: const BoxConstraints(),
//               padding: EdgeInsets.zero,
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   /// Build loading state for search results
//   Widget _buildLoadingState(String message) {
//     return Center(
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           const CircularProgressIndicator(
//             valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
//           ),
//           SizedBox(height: 16.h),
//           Text(
//             message,
//             style: TextStyle(
//               fontSize: 16.sp,
//               color: Colors.grey.shade600,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   /// Build empty state with icon and message
//   Widget _buildEmptyState(String title, String subtitle, IconData icon) {
//     return Center(
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           Icon(
//             icon,
//             size: 64.sp,
//             color: Colors.grey.shade400,
//           ),
//           SizedBox(height: 16.h),
//           Text(
//             title,
//             style: TextStyle(
//               fontSize: 18.sp,
//               fontWeight: FontWeight.w500,
//               color: Colors.grey.shade700,
//             ),
//             textAlign: TextAlign.center,
//           ),
//           SizedBox(height: 8.h),
//           Padding(
//             padding: EdgeInsets.symmetric(horizontal: 32.w),
//             child: Text(
//               subtitle,
//               style: TextStyle(
//                 fontSize: 14.sp,
//                 color: Colors.grey.shade600,
//               ),
//               textAlign: TextAlign.center,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// // https://www.transfernow.net/dl/20250823U7Hc8LSo
