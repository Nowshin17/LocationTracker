import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:device_info_plus/device_info_plus.dart';
import '../../../routes/app_routes.dart';

class MainScreenController extends GetxController {
  String? deviceId;

  @override
  void onInit() {
    super.onInit();
    _getOrCreateDeviceId();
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
}
