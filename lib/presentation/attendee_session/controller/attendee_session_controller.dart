import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_core/firebase_core.dart';
import '../../../data/models/location_data.dart';
import '../../../data/services/firebase_location_service.dart';

class AttendeeSessionController extends GetxController {
  LocationData? checkpointData;
  String? currentUserDeviceId;
  String? targetLocationDeviceId; // The device ID of the location to join
  bool isLoadingLocation = false;
  Timer? _refreshTimer;

  // Checkpoint data
  String get checkpointName =>
      checkpointData != null 
          ? 'Checkpoint ${checkpointData!.deviceId.substring(0, 6)}'
          : 'No Checkpoint';
  String get checkpointAddress => 'Fetched from backend';
  LatLng get checkpointLocation =>
      checkpointData != null 
          ? LatLng(checkpointData!.latitude, checkpointData!.longitude)
          : const LatLng(0.0, 0.0);
  double get checkpointRadius => checkpointData?.radiusInMeters ?? 0.0;

  // Checked-in users (from backend)
  Set<String> get checkedInUsers => checkpointData?.checkedInUsers ?? <String>{};
  int get currentAttendees => checkedInUsers.length;

  // User location and distance
  LatLng? userLocation;
  double distanceToCheckpoint = 0.0;
  bool isInsideRadius = false;

  // Session state
  bool isCheckedIn = false;

  @override
  void onInit() {
    super.onInit();
    _initialiseSession();
    _startRefreshTimer();
  }

  @override
  void onClose() {
    _refreshTimer?.cancel();
    super.onClose();
  }

  Future<void> _initialiseSession() async {
    final prefs = await SharedPreferences.getInstance();
    currentUserDeviceId = prefs.getString('device_id');
    if (currentUserDeviceId == null) {
      Get.snackbar(
        'Device ID missing',
        'Unable to identify this device. Restart the app to register the device ID.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    // Load the active location from Firebase
    await _loadActiveLocation();
    await _getCurrentLocation();
    _startLocationTracking();
  }

  // Load checkpoint data from Firebase
  Future<void> _loadCheckpointData() async {
    if (targetLocationDeviceId != null) {
      try {
        checkpointData = await FirebaseLocationService.getLocationObject(
          targetLocationDeviceId!,
          loadCheckedInUsers: true,
        );
        
        if (checkpointData != null) {
          isCheckedIn = checkpointData!.checkedInUsers.contains(currentUserDeviceId);
          update();
        } else {
          Get.snackbar(
            'Error',
            'Checkpoint not found. Please check if the location is active.',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red,
            colorText: Colors.white,
          );
        }
      } catch (e) {
        print('Error loading checkpoint data: $e');
        Get.snackbar(
          'Error',
          'Failed to load checkpoint data: $e',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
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

      userLocation = LatLng(position.latitude, position.longitude);
      _calculateDistance();
      update();
    } catch (e) {
      // Handle location error
      print('Location error: $e');
    }
  }

  // Start location tracking
  void _startLocationTracking() {
    Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 5,
      ),
    ).listen((Position position) {
      userLocation = LatLng(position.latitude, position.longitude);
      _calculateDistance();
      update();
    });
  }

  // Calculate distance to checkpoint
  void _calculateDistance() {
    if (userLocation != null) {
      const Distance distance = Distance();
      distanceToCheckpoint = distance.as(
        LengthUnit.Meter,
        userLocation!,
        checkpointLocation,
      );

      final bool wasInside = isInsideRadius;
      isInsideRadius = distanceToCheckpoint <= checkpointRadius;
      if (wasInside && !isInsideRadius && isCheckedIn) {
        _autoCheckout(); // This is now async but we don't await it
        return;
      }
      update();
    }
  }

  // Check in functionality with automatic radius verification
  Future<void> checkIn() async {
    if (currentUserDeviceId == null || targetLocationDeviceId == null) {
      Get.snackbar(
        'Device ID missing',
        'Unable to check in without a device identifier.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }
    
    // First verify if user is within radius
    _verifyUserLocation();

    if (isInsideRadius && !isCheckedIn) {
      try {
        // Use Firebase service to check in user
        final success = await FirebaseLocationService.checkInUser(
          targetLocationDeviceId!,
          currentUserDeviceId!,
        );
        
        if (success) {
          isCheckedIn = true;
          // Reload checkpoint data to get updated user list
          await _loadCheckpointData();
          update();

          // Show success toast
          Get.snackbar(
            'Check-in Successful!',
            'You are within ${checkpointRadius.toInt()}m radius. Welcome!',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.green,
            colorText: Colors.white,
            duration: const Duration(seconds: 3),
            margin: const EdgeInsets.all(16.0),
            borderRadius: 8,
            icon: const Icon(Icons.check_circle, color: Colors.white),
          );
        } else {
          Get.snackbar(
            'Check-in Failed',
            'Failed to check in to Firebase. Please try again.',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red,
            colorText: Colors.white,
            duration: const Duration(seconds: 3),
            margin: const EdgeInsets.all(16.0),
            borderRadius: 8,
            icon: const Icon(Icons.error, color: Colors.white),
          );
        }
      } catch (e) {
        print('Error checking in: $e');
        Get.snackbar(
          'Check-in Failed',
          'Error checking in: $e',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
          margin: const EdgeInsets.all(16.0),
          borderRadius: 8,
          icon: const Icon(Icons.error, color: Colors.white),
        );
      }
    } else if (!isInsideRadius) {
      // Show error message if user is outside radius
      Get.snackbar(
        'Check-in Failed',
        'You are ${distanceToCheckpoint.toInt()}m away from the check-in point. Please move within ${checkpointRadius.toInt()}m radius.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 4),
        margin: const EdgeInsets.all(16.0),
        borderRadius: 8,
        icon: const Icon(Icons.location_off, color: Colors.white),
      );
    } else if (isCheckedIn) {
      // User already checked in
      Get.snackbar(
        'Already Checked In',
        'You have already checked in to this event.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.blue,
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
        margin: const EdgeInsets.all(16.0),
        borderRadius: 8,
        icon: const Icon(Icons.info, color: Colors.white),
      );
    }
  }

  Future<void> _autoCheckout() async {
    if (!isCheckedIn || currentUserDeviceId == null || targetLocationDeviceId == null) {
      return;
    }

    try {
      // Use Firebase service to check out user
      final success = await FirebaseLocationService.checkOutUser(
        targetLocationDeviceId!,
        currentUserDeviceId!,
      );
      
      if (success) {
        isCheckedIn = false;
        // Reload checkpoint data to get updated user list
        await _loadCheckpointData();
        update();

        Get.snackbar(
          'Checked out automatically',
          'You moved outside the ${checkpointRadius.toInt()}m radius.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.orange,
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
          margin: const EdgeInsets.all(16.0),
          borderRadius: 8,
          icon: const Icon(Icons.warning_amber_rounded, color: Colors.white),
        );
      } else {
        print('Failed to check out user from Firebase');
      }
    } catch (e) {
      print('Error during auto checkout: $e');
    }
  }

  // Function to verify user location against checkpoint radius
  void _verifyUserLocation() {
    if (userLocation != null) {
      const Distance distance = Distance();
      distanceToCheckpoint = distance.as(
        LengthUnit.Meter,
        userLocation!,
        checkpointLocation,
      );

      final bool wasInside = isInsideRadius;
      isInsideRadius = distanceToCheckpoint <= checkpointRadius;
      if (wasInside && !isInsideRadius && isCheckedIn) {
        _autoCheckout(); // This is now async but we don't await it
        return;
      }
      update();
    }
  }

  // Format distance for display
  String get formattedDistance {
    if (distanceToCheckpoint < 1000) {
      return '${distanceToCheckpoint.toInt()} m away';
    } else {
      return '${(distanceToCheckpoint / 1000).toStringAsFixed(1)} km away';
    }
  }

  // Get button text based on state
  String get buttonText {
    if (isCheckedIn) {
      return "✓ Checked In";
    } else if (isInsideRadius) {
      return 'Check In Now';
    } else {
      return 'Too Far - Move Closer';
    }
  }

  // Get button enabled state - always enabled to allow verification attempts
  bool get isButtonEnabled {
    return !isCheckedIn; // Allow check-in attempts even when outside radius
  }

  // Get button hint text
  String? get buttonHint {
    if (!isInsideRadius && !isCheckedIn) {
      return 'You are ${distanceToCheckpoint.toInt()}m away. Move within ${checkpointRadius.toInt()}m radius to check in.';
    } else if (isInsideRadius && !isCheckedIn) {
      return 'You are within range! Tap to check in.';
    } else if (isCheckedIn) {
      return 'Successfully checked in to the event.';
    }
    return null;
  }

  String get formattedTimestamp {
    if (checkpointData != null) {
      final created = checkpointData!.createdOn;
      return '${created.day}/${created.month}/${created.year} at ${created.hour}:${created.minute.toString().padLeft(2, '0')}';
    }
    return 'No timestamp available';
  }

  String get ownerDeviceInfo {
    if (checkpointData != null) {
      return 'Owner: ${checkpointData!.deviceId}';
    }
    return 'No owner information';
  }

  String get userLocationCoords {
    if (userLocation != null) {
      return 'Current Location: ${userLocation!.latitude.toStringAsFixed(4)}, ${userLocation!.longitude.toStringAsFixed(4)}';
    }
    return 'Fetching current location...';
  }

  // Load the single active location from Firebase
  Future<void> _loadActiveLocation() async {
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
        );
        return;
      }

      isLoadingLocation = true;
      update();
      
      final activeLocation = await FirebaseLocationService.getActiveLocation();
      
      if (activeLocation != null) {
        checkpointData = activeLocation;
        targetLocationDeviceId = activeLocation.deviceId;
        isCheckedIn = activeLocation.checkedInUsers.contains(currentUserDeviceId);
        update();
      } else {
        Get.snackbar(
          'No Active Location',
          'No check-in location is currently active. Please create one first.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.orange,
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
      }
    } catch (e) {
      print('Error loading active location: $e');
      Get.snackbar(
        'Error',
        'Failed to load active location: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
    } finally {
      isLoadingLocation = false;
      update();
    }
  }

  // Method to set target location device ID (called from external sources)
  Future<void> setTargetLocation(String deviceId) async {
    targetLocationDeviceId = deviceId;
    await _loadCheckpointData();
    update();
  }

  // Start the 30-second refresh timer
  void _startRefreshTimer() {
    _refreshTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      if (checkpointData != null) {
        _refreshCheckpointData();
      }
    });
  }

  // Refresh checkpoint data
  Future<void> _refreshCheckpointData() async {
    try {
      final updatedLocation = await FirebaseLocationService.getLocationObject(
        targetLocationDeviceId!,
        loadCheckedInUsers: true,
      );
      
      if (updatedLocation != null) {
        checkpointData = updatedLocation;
        isCheckedIn = updatedLocation.checkedInUsers.contains(currentUserDeviceId);
        update();
      }
    } catch (e) {
      print('Error refreshing checkpoint data: $e');
    }
  }
}
