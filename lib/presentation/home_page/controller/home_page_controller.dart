import 'package:get/get.dart';

class HomePageController extends GetxController {
  // Regular variables (not observable)
  int counter = 0;

  // Methods
  void incrementCounter() {
    counter++;
    update(); // This will trigger GetBuilder to rebuild
  }

  void decrementCounter() {
    counter--;
    update(); // This will trigger GetBuilder to rebuild
  }

  void resetCounter() {
    counter = 0;
    update(); // This will trigger GetBuilder to rebuild
  }
}
