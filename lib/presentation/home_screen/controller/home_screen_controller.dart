import 'package:get/get.dart';
import '../../../routes/app_routes.dart';

class MainScreenController extends GetxController {
  // Navigate to home screen
  void navigateToHome() {
    Get.toNamed(AppRoutes.home);
  }

  // Navigate to attendee session
  void navigateToAttendeeSession() {
    Get.toNamed(AppRoutes.attendeeSession);
  }
}
