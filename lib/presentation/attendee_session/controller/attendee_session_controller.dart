import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import '../../../data/models/event_model.dart';
import '../../../data/services/demo_data_service.dart';

class AttendeeSessionController extends GetxController {
  // Event data from model
  late EventModel currentEvent;

  // Checkpoint data (derived from event model)
  String get checkpointName =>
      "Event ${currentEvent.ownerDeviceId.substring(0, 8)}";
  String get checkpointAddress => "123 Main Street, Downtown";
  LatLng get checkpointLocation => currentEvent.eventLatLng;
  double get checkpointRadius => currentEvent.radius;

  // User location and distance
  LatLng? userLocation;
  double distanceToCheckpoint = 0.0;
  bool isInsideRadius = false;

  // Session state
  bool isCheckedIn = false;
  bool isSessionActive = true;

  // Live counter (from event model)
  int get currentAttendees => currentEvent.livePeople;

  @override
  void onInit() {
    super.onInit();
    // Initialize with demo data
    currentEvent = DemoDataService.getDemoEvent();
    // Set demo user location immediately
    _setDemoUserLocation();
    _getCurrentLocation();
    _startLocationTracking();
    _startLiveCounter();
  }

  // Set demo user location for immediate map display
  void _setDemoUserLocation() {
    // Set a demo location near the checkpoint for testing
    userLocation = const LatLng(
      37.7759,
      -122.4184,
    ); // Slightly offset from checkpoint
    _calculateDistance();
    update();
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
        // Update event with simulated live people count
        currentEvent = DemoDataService.getDemoEventWithUpdatedCount();
        update();
        _startLiveCounter(); // Continue the cycle
      }
    });
  }

  // Check in functionality with automatic radius verification
  void checkIn() {
    // First verify if user is within radius
    _verifyUserLocation();

    if (isInsideRadius && !isCheckedIn) {
      isCheckedIn = true;
      // Increment counter when user checks in
      currentEvent = currentEvent.copyWith(
        livePeople: currentEvent.livePeople + 1,
      );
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

  // Function to verify user location against checkpoint radius
  void _verifyUserLocation() {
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

  // Method to get event data as JSON
  Map<String, dynamic> getEventAsJson() {
    return currentEvent.toJson();
  }

  // Method to load a different demo event
  void loadRandomDemoEvent() {
    currentEvent = DemoDataService.getRandomDemoEvent();
    _calculateDistance(); // Recalculate distance for new event
    update();
  }

  void switchDemoUserLocation() {
    final demoLocations = [
      const LatLng(37.7759, -122.4184), // Near checkpoint
      const LatLng(37.7849, -122.4094), // Further away
      const LatLng(37.7649, -122.4294), // Different direction
      const LatLng(37.7549, -122.4394), // Far from checkpoint
    ];

    final randomIndex =
        DateTime.now().millisecondsSinceEpoch % demoLocations.length;
    userLocation = demoLocations[randomIndex];
    _calculateDistance();
    update();
  }

  String get formattedTimestamp {
    return '${currentEvent.timestamp.day}/${currentEvent.timestamp.month}/${currentEvent.timestamp.year} at ${currentEvent.timestamp.hour}:${currentEvent.timestamp.minute.toString().padLeft(2, '0')}';
  }

  String get ownerDeviceInfo {
    return 'Owner: ${currentEvent.ownerDeviceId}';
  }

  String get demoUserLocationCoords {
    if (userLocation != null) {
      return 'Current Location: ${userLocation!.latitude.toStringAsFixed(4)}, ${userLocation!.longitude.toStringAsFixed(4)}';
    }
    return 'User: Demo location (37.7759, -122.4184)';
  }
}
