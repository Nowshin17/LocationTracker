import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_core/firebase_core.dart';
import '../../../data/models/location_data.dart';
import '../../../data/services/firebase_location_service.dart';

class HomePageController extends GetxController {
  // Location and map variables
  GoogleMapController? mapController;
  LatLng? selectedLocation;
  double radius = 50.0; // Default radius in meters
  bool isLocationSelected = false;
  bool isLive = false;
  String? currentDeviceId;
  LocationData? currentLocationData;
  Timer? _refreshTimer;

  // Predefined radius values
  final List<double> radiusValues = [25.0, 50.0, 100.0, 200.0];

  // Default location (you can change this to your preferred default)
  LatLng defaultLocation = const LatLng(37.7749, -122.4194); // San Francisco

  @override
  void onInit() {
    super.onInit();
    _getDeviceId();
    _getCurrentLocation();
    _startRefreshTimer();
  }

  @override
  void onClose() {
    _refreshTimer?.cancel();
    super.onClose();
  }

  // Get device ID from SharedPreferences
  Future<void> _getDeviceId() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      currentDeviceId = prefs.getString('device_id');
    } catch (e) {
      print('Error getting device ID: $e');
    }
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
  Future<void> goLive() async {
    if (isLocationSelected && !isLive && currentDeviceId != null) {
      try {
        // Check if Firebase is initialized
        if (!Firebase.apps.isNotEmpty) {
          Get.snackbar(
            'Firebase Error',
            'Firebase is not initialized. Please restart the app.',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red,
            colorText: Colors.white,
            duration: const Duration(seconds: 3),
            margin: const EdgeInsets.all(16.0),
            borderRadius: 8,
          );
          return;
        }

        // Check if there's already an active location
        final existingLocation = await FirebaseLocationService.getActiveLocation();
        if (existingLocation != null) {
          // Show warning that existing location will be replaced
          Get.snackbar(
            'Warning',
            'An active location already exists. Creating a new one will replace the existing location.',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.orange,
            colorText: Colors.white,
            duration: const Duration(seconds: 3),
            margin: const EdgeInsets.all(16.0),
            borderRadius: 8,
          );
        }

        // Create LocationData object
        currentLocationData = LocationData(
          deviceId: currentDeviceId!,
          latitude: selectedLocation!.latitude,
          longitude: selectedLocation!.longitude,
          createdOn: DateTime.now(),
          radiusInMeters: radius,
          checkedInUsers: const <String>{},
        );

        // Save to Firebase (this will automatically deactivate any existing location)
        final success = await FirebaseLocationService.createLocation(currentLocationData!);
        
        if (success) {
          isLive = true;
          update();

          // Show success toast
          Get.snackbar(
            'Success',
            'Check-in point is live and saved to Firebase.',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.green,
            colorText: Colors.white,
            duration: const Duration(seconds: 2),
            margin: const EdgeInsets.all(16.0),
            borderRadius: 8,
          );
        } else {
          // Show error toast
          Get.snackbar(
            'Error',
            'Failed to save check-in point to Firebase.',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red,
            colorText: Colors.white,
            duration: const Duration(seconds: 2),
            margin: const EdgeInsets.all(16.0),
            borderRadius: 8,
          );
        }
      } catch (e) {
        print('Error going live: $e');
        Get.snackbar(
          'Error',
          'Failed to create check-in point: $e',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
          margin: const EdgeInsets.all(16.0),
          borderRadius: 8,
        );
      }
    } else if (currentDeviceId == null) {
      Get.snackbar(
        'Error',
        'Device ID not found. Please restart the app.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
        margin: const EdgeInsets.all(16.0),
        borderRadius: 8,
      );
    }
  }

  // Stop live tracking
  Future<void> stopLive() async {
    if (isLive && currentDeviceId != null) {
      try {
        // Delete from Firebase
        final success = await FirebaseLocationService.deleteLocation(currentDeviceId!);
        
        if (success) {
          isLive = false;
          currentLocationData = null;
          update();

          // Show success toast
          Get.snackbar(
            'Success',
            'Check-in point deactivated and removed from Firebase.',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.orange,
            colorText: Colors.white,
            duration: const Duration(seconds: 2),
            margin: const EdgeInsets.all(16.0),
            borderRadius: 8,
          );
        } else {
          // Show error toast
          Get.snackbar(
            'Error',
            'Failed to deactivate check-in point.',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red,
            colorText: Colors.white,
            duration: const Duration(seconds: 2),
            margin: const EdgeInsets.all(16.0),
            borderRadius: 8,
          );
        }
      } catch (e) {
        print('Error stopping live: $e');
        Get.snackbar(
          'Error',
          'Failed to deactivate check-in point: $e',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
          margin: const EdgeInsets.all(16.0),
          borderRadius: 8,
        );
      }
    } else {
      isLive = false;
      update();
    }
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

  // Start the 30-second refresh timer
  void _startRefreshTimer() {
    _refreshTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      if (isLive && currentDeviceId != null) {
        _refreshCurrentLocation();
      }
    });
  }

  // Refresh current location data
  Future<void> _refreshCurrentLocation() async {
    try {
      final updatedLocation = await FirebaseLocationService.getLocationObject(
        currentDeviceId!,
        loadCheckedInUsers: true,
      );
      
      if (updatedLocation != null) {
        currentLocationData = updatedLocation;
        update();
      }
    } catch (e) {
      print('Error refreshing current location: $e');
    }
  }

  // Remove location completely
  Future<void> removeLocation() async {
    if (currentDeviceId != null) {
      // Show confirmation dialog
      final confirmed = await Get.dialog<bool>(
        AlertDialog(
          title: const Text('Remove Check-in Location'),
          content: const Text(
            'Are you sure you want to remove this check-in location? This action cannot be undone and all attendees will be disconnected.',
          ),
          actions: [
            TextButton(
              onPressed: () => Get.back(result: false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Get.back(result: true),
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Remove'),
            ),
          ],
        ),
      );

      if (confirmed != true) return;

      try {
        // Check if Firebase is initialized
        if (!Firebase.apps.isNotEmpty) {
          Get.snackbar(
            'Firebase Error',
            'Firebase is not initialized. Please restart the app.',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red,
            colorText: Colors.white,
            duration: const Duration(seconds: 3),
            margin: const EdgeInsets.all(16.0),
            borderRadius: 8,
          );
          return;
        }

        // Delete the location from Firebase
        final success = await FirebaseLocationService.deleteLocation(currentDeviceId!);
        
        if (success) {
          // Reset the state
          isLive = false;
          isLocationSelected = false;
          selectedLocation = null;
          currentLocationData = null;
          update();

          // Show success message
          Get.snackbar(
            'Success',
            'Check-in location has been removed.',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.green,
            colorText: Colors.white,
            duration: const Duration(seconds: 2),
            margin: const EdgeInsets.all(16.0),
            borderRadius: 8,
          );

          // Navigate back to home screen
          Get.offAllNamed('/');
        } else {
          // Show error message
          Get.snackbar(
            'Error',
            'Failed to remove check-in location.',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red,
            colorText: Colors.white,
            duration: const Duration(seconds: 2),
            margin: const EdgeInsets.all(16.0),
            borderRadius: 8,
          );
        }
      } catch (e) {
        print('Error removing location: $e');
        Get.snackbar(
          'Error',
          'Failed to remove location: $e',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
          margin: const EdgeInsets.all(16.0),
          borderRadius: 8,
        );
      }
    }
  }
}
