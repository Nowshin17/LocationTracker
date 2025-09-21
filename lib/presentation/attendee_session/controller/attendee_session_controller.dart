import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

class AttendeeSessionController extends GetxController {
  // Checkpoint data
  String checkpointName = "Event ";
  String checkpointAddress = "123 Main Street, Downtown";
  LatLng checkpointLocation = const LatLng(37.7749, -122.4194);
  double checkpointRadius = 50.0; // meters

  // User location and distance
  LatLng? userLocation;
  double distanceToCheckpoint = 0.0;
  bool isInsideRadius = false;

  // Session state
  bool isCheckedIn = false;
  bool isSessionActive = true;

  // Live counter
  int currentAttendees = 37;

  @override
  void onInit() {
    super.onInit();
    _getCurrentLocation();
    _startLocationTracking();
    _startLiveCounter();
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
        distanceFilter: 5, // Update every 5 meters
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

      isInsideRadius = distanceToCheckpoint <= checkpointRadius;
      update();
    }
  }

  // Start live counter updates
  void _startLiveCounter() {
    // Simulate live counter updates every 3 seconds
    Future.delayed(const Duration(seconds: 3), () {
      if (isSessionActive) {
        // Simulate random changes in attendee count
        final random = DateTime.now().millisecondsSinceEpoch % 3;
        if (random == 0) {
          currentAttendees = (currentAttendees + 1).clamp(30, 50);
        } else if (random == 1) {
          currentAttendees = (currentAttendees - 1).clamp(30, 50);
        }
        update();
        _startLiveCounter(); // Continue the cycle
      }
    });
  }

  // Check in functionality
  void checkIn() {
    if (isInsideRadius && !isCheckedIn) {
      isCheckedIn = true;
      currentAttendees++; // Increment counter when user checks in
      update();

      // Show success toast
      Get.snackbar(
        'Success',
        'You have successfully checked in!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
        margin: const EdgeInsets.all(16.0),
        borderRadius: 8,
      );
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
      return "You're checked in";
    } else if (isInsideRadius) {
      return 'Check In';
    } else {
      return 'Move closer';
    }
  }

  // Get button enabled state
  bool get isButtonEnabled {
    return isInsideRadius && !isCheckedIn;
  }

  // Get button hint text
  String? get buttonHint {
    if (!isInsideRadius && !isCheckedIn) {
      return 'You need to be within ${checkpointRadius.toInt()}m to check in';
    }
    return null;
  }
}
