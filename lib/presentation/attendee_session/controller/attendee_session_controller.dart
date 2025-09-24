import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../data/models/location_data.dart';

class AttendeeSessionController extends GetxController {
  late LocationData checkpointData;
  String? currentUserDeviceId;

  // Checkpoint data
  String get checkpointName =>
      'Checkpoint ${checkpointData.deviceId.substring(0, 6)}';
  String get checkpointAddress => 'Fetched from backend';
  LatLng get checkpointLocation =>
      LatLng(checkpointData.latitude, checkpointData.longitude);
  double get checkpointRadius => checkpointData.radiusInMeters;

  // Checked-in users (from backend)
  Set<String> get checkedInUsers => checkpointData.checkedInUsers;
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
    checkpointData = LocationData(
      deviceId: 'checkpoint_device_001',
      latitude: 23.7749,
      longitude: 90.4194,
      createdOn: DateTime.now(),
      radiusInMeters: 75.0,
      checkedInUsers: <String>{'device_001', 'device_002'},
    );

    _initialiseSession();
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

    isCheckedIn = checkpointData.checkedInUsers.contains(currentUserDeviceId);
    update();

    await _getCurrentLocation();
    _startLocationTracking();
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
        _autoCheckout();
        return;
      }
      update();
    }
  }

  // Check in functionality with automatic radius verification
  void checkIn() {
    if (currentUserDeviceId == null) {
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
      isCheckedIn = true;
      final updatedUsers = Set<String>.from(checkedInUsers)
        ..add(currentUserDeviceId!);
      checkpointData = checkpointData.copyWith(checkedInUsers: updatedUsers);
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

  void _autoCheckout() {
    if (!isCheckedIn || currentUserDeviceId == null) {
      return;
    }

    final updatedUsers = Set<String>.from(checkedInUsers)
      ..remove(currentUserDeviceId);
    checkpointData = checkpointData.copyWith(checkedInUsers: updatedUsers);
    isCheckedIn = false;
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
        _autoCheckout();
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
    final created = checkpointData.createdOn;
    return '${created.day}/${created.month}/${created.year} at ${created.hour}:${created.minute.toString().padLeft(2, '0')}';
  }

  String get ownerDeviceInfo {
    return 'Owner: ${checkpointData.deviceId}';
  }

  String get userLocationCoords {
    if (userLocation != null) {
      return 'Current Location: ${userLocation!.latitude.toStringAsFixed(4)}, ${userLocation!.longitude.toStringAsFixed(4)}';
    }
    return 'Fetching current location...';
  }
}
