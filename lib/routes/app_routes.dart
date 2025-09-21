import 'package:get/get.dart';
import 'package:locationtracker/presentation/creatCheckIn/view/create_check_in_page.dart';
import 'package:locationtracker/presentation/home_screen/view/home_screen.dart';


class AppRoutes {
  static const String main = '/';
  static const String home = '/home';

  static List<GetPage> routes = [
    GetPage(name: main, page: () => const HomeScreen()),
    GetPage(name: home, page: () => const CreateCheckInScreen()),
  ];
}
