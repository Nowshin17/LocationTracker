import 'package:get/get.dart';
import '../presentation/main_screen/view/main_screen.dart';
import '../presentation/home_page/view/home_page_screen.dart';

class AppRoutes {
  static const String main = '/';
  static const String home = '/home';

  static List<GetPage> routes = [
    GetPage(name: main, page: () => const MainScreen()),
    GetPage(name: home, page: () => const HomePageScreen()),
  ];
}
