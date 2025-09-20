import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controller/home_page_controller.dart';

class HomePageScreen extends StatelessWidget {
  const HomePageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Initialize the controller
    final HomePageController controller = Get.put(HomePageController());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Location Tracker'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Text(
              'Welcome to Location Tracker!',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            const Text('Counter Demo with GetX:'),
            const SizedBox(height: 20),
            // Using GetX reactive updates with update() method
            GetBuilder<HomePageController>(
              builder:
                  (controller) => Text(
                    '${controller.counter}',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  onPressed: controller.decrementCounter,
                  child: const Icon(Icons.remove),
                ),
                ElevatedButton(
                  onPressed: controller.resetCounter,
                  child: const Text('Reset'),
                ),
                ElevatedButton(
                  onPressed: controller.incrementCounter,
                  child: const Icon(Icons.add),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
