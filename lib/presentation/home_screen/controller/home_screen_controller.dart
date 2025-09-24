import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:device_info_plus/device_info_plus.dart';
import '../../../routes/app_routes.dart';
import '../../../data/services/firebase_location_service.dart';
import '../../../data/models/location_data.dart';

class MainScreenController extends GetxController {
  String? deviceId;
  LocationData? activeLocation;
  bool isOwner = false;
  bool isLoading = false;
  Timer? _refreshTimer;

  @override
  void onInit() {
    super.onInit();
    _getOrCreateDeviceId();
    _checkActiveLocation();
    _startRefreshTimer();
  }

  @override
  void onClose() {
    _refreshTimer?.cancel();
    super.onClose();
  }

  // Get or create device ID
  Future<void> _getOrCreateDeviceId() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      deviceId = prefs.getString('device_id');

      if (deviceId == null) {
        // Generate new device ID
        final deviceInfo = DeviceInfoPlugin();
        final androidInfo = await deviceInfo.androidInfo;
        deviceId = androidInfo.id; // Use Android ID as device identifier

        // Save to SharedPreferences
        await prefs.setString('device_id', deviceId!);
      }
    } catch (e) {
      // Fallback: generate a simple UUID if device info fails
      deviceId = DateTime.now().millisecondsSinceEpoch.toString();
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('device_id', deviceId!);
    }
  }

  // Navigate to home screen
  void navigateToHome() {
    Get.toNamed(AppRoutes.home);
  }

  // Navigate to attendee session
  void navigateToAttendeeSession() {
    Get.toNamed(AppRoutes.attendeeSession);
  }

  // Get device ID (for external use)
  String? getDeviceId() {
    return deviceId;
  }

  // Check if device ID is ready
  bool get isDeviceIdReady => deviceId != null;

  // Check if there's an active location and determine user's role
  Future<void> _checkActiveLocation() async {
    try {
      isLoading = true;
      update();

      activeLocation = await FirebaseLocationService.getActiveLocation();
      
      if (activeLocation != null) {
        // Check if current user is the owner
        isOwner = activeLocation!.deviceId == deviceId;
      } else {
        isOwner = false;
      }
    } catch (e) {
      print('Error checking active location: $e');
      activeLocation = null;
      isOwner = false;
    } finally {
      isLoading = false;
      update();
    }
  }

  // Navigate based on user's role
  void navigateToAppropriateScreen() {
    if (activeLocation == null) {
      // No active location - show create check-in option
      navigateToHome();
    } else if (isOwner) {
      // User is the owner - show created check-in view
      navigateToCreatedCheckIn();
    } else {
      // Someone else created it - show attendee session
      navigateToAttendeeSession();
    }
  }

  // Navigate to created check-in view (for owners)
  void navigateToCreatedCheckIn() {
    Get.toNamed(AppRoutes.home); // This will show the created check-in view
  }

  // Get attendee count
  int get attendeeCount => activeLocation?.checkedInUsers.length ?? 0;

  // Start the 30-second refresh timer
  void _startRefreshTimer() {
    _refreshTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      if (activeLocation != null) {
        _refreshActiveLocation();
      }
    });
  }

  // Refresh active location data (for manual refresh)
  Future<void> refreshActiveLocation() async {
    await _checkActiveLocation();
  }

  // Refresh active location data (for timer)
  Future<void> _refreshActiveLocation() async {
    try {
      final updatedLocation = await FirebaseLocationService.getActiveLocation();
      
      if (updatedLocation != null) {
        activeLocation = updatedLocation;
        update();
      } else {
        // Location was deactivated
        activeLocation = null;
        isOwner = false;
        update();
      }
    } catch (e) {
      print('Error refreshing active location: $e');
    }
  }

  // Remove active location
  Future<void> removeActiveLocation() async {
    if (deviceId != null && activeLocation != null) {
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
        // Delete the location from Firebase
        final success = await FirebaseLocationService.deleteLocation(deviceId!);
        
        if (success) {
          // Reset the state
          activeLocation = null;
          isOwner = false;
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
        print('Error removing active location: $e');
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
