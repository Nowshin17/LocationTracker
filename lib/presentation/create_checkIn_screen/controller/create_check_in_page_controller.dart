import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';

class HomePageController extends GetxController {
  // Location and map variables
  GoogleMapController? mapController;
  LatLng? selectedLocation;
  double radius = 50.0; // Default radius in meters
  bool isLocationSelected = false;
  bool isLive = false;

  // Predefined radius values
  final List<double> radiusValues = [25.0, 50.0, 100.0, 200.0];

  // Default location (you can change this to your preferred default)
  LatLng defaultLocation = const LatLng(37.7749, -122.4194); // San Francisco

  @override
  void onInit() {
    super.onInit();
    _getCurrentLocation();
  }

  // Get current location
  Future<void> _getCurrentLocation() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        return;
      }

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      selectedLocation = LatLng(position.latitude, position.longitude);
      isLocationSelected = true;
      update();
    } catch (e) {
      // If location access fails, use default location
      selectedLocation = defaultLocation;
      isLocationSelected = true;
      update();
    }
  }

  // Update map controller
  void onMapCreated(GoogleMapController controller) {
    mapController = controller;
  }

  // Handle map tap to select location
  void onMapTap(LatLng location) {
    selectedLocation = location;
    isLocationSelected = true;
    update();
  }

  // Update radius
  void updateRadius(double newRadius) {
    radius = newRadius;
    update();
  }

  // Go live functionality
  void goLive() {
    if (isLocationSelected && !isLive) {
      isLive = true;
      update();

      // here need to send the firebase data


      // Show success toast
      Get.snackbar(
        'Success',
        'Check-in point is live.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
        margin: const EdgeInsets.all(16.0),
        borderRadius: 8,
      );
    }
  }

  // Stop live tracking
  void stopLive() {
    isLive = false;
    update();
  }

  // Get map markers
  Set<Marker> get markers {
    if (selectedLocation == null) return {};

    return {
      Marker(
        markerId: const MarkerId('checkin_point'),
        position: selectedLocation!,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
      ),
    };
  }

  // Get map circles for radius overlay
  Set<Circle> get circles {
    if (selectedLocation == null) return {};

    return {
      Circle(
        circleId: const CircleId('radius_circle'),
        center: selectedLocation!,
        radius: radius,
        fillColor: Colors.blue.withOpacity(0.2),
        strokeColor: Colors.blue,
        strokeWidth: 2,
      ),
    };
  }
}
