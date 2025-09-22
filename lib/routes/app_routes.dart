import 'package:get/get.dart';
import 'package:locationtracker/presentation/create_checkIn_screen/view/create_check_in_page.dart';

import 'package:locationtracker/presentation/home_screen/view/home_screen.dart';
import 'package:locationtracker/presentation/attendee_session/view/attendee_session_screen.dart';

class AppRoutes {
  static const String main = '/';
  static const String home = '/home';
  static const String attendeeSession = '/attendee-session';

  static List<GetPage> routes = [
    GetPage(name: main, page: () => const HomeScreen()),
    GetPage(name: home, page: () => const CreateCheckInScreen()),
    GetPage(name: attendeeSession, page: () => const AttendeeSessionScreen()),
  ];
}
