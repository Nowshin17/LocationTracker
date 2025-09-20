import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../controller/home_page_controller.dart';

class HomePageScreen extends StatelessWidget {
  const HomePageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Initialize the controller
    Get.put(HomePageController());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Check-In'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        centerTitle: true,
      ),
      body: GetBuilder<HomePageController>(
        builder:
            (controller) => Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  // Map Card
                  Expanded(
                    flex: 3,
                    child: Card(
                      elevation: 4,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child:
                            controller.selectedLocation != null
                                ? GoogleMap(
                                  onMapCreated: controller.onMapCreated,
                                  initialCameraPosition: CameraPosition(
                                    target: controller.selectedLocation!,
                                    zoom: 15.0,
                                  ),
                                  markers: controller.markers,
                                  circles: controller.circles,
                                  onTap: controller.onMapTap,
                                  myLocationEnabled: true,
                                  myLocationButtonEnabled: true,
                                  zoomControlsEnabled: false,
                                )
                                : const Center(
                                  child: CircularProgressIndicator(),
                                ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Radius Slider Section
                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Radius: ${controller.radius.toInt()}m',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 12),
                          SliderTheme(
                            data: SliderTheme.of(context).copyWith(
                              activeTrackColor: Colors.deepPurple,
                              inactiveTrackColor: Colors.deepPurple.withOpacity(
                                0.3,
                              ),
                              thumbColor: Colors.deepPurple,
                              overlayColor: Colors.deepPurple.withOpacity(0.2),
                              valueIndicatorColor: Colors.deepPurple,
                              valueIndicatorTextStyle: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            child: Slider(
                              value: controller.radius,
                              min: 25.0,
                              max: 200.0,
                              divisions: 3,
                              label: '${controller.radius.toInt()}m',
                              onChanged: controller.updateRadius,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children:
                                controller.radiusValues.map((value) {
                                  return GestureDetector(
                                    onTap: () => controller.updateRadius(value),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color:
                                            controller.radius == value
                                                ? Colors.deepPurple
                                                : Colors.grey.withOpacity(0.2),
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      child: Text(
                                        '${value.toInt()}m',
                                        style: TextStyle(
                                          color:
                                              controller.radius == value
                                                  ? Colors.white
                                                  : Colors.grey[600],
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  );
                                }).toList(),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Go Live Button
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed:
                          controller.isLocationSelected && !controller.isLive
                              ? controller.goLive
                              : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            controller.isLive ? Colors.red : Colors.deepPurple,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 2,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            controller.isLive ? Icons.stop : Icons.play_arrow,
                            size: 24,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            controller.isLive ? 'Stop Live' : 'Go Live',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  if (controller.isLive) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.red.withOpacity(0.3)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: Colors.red,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            'Check-in point is live',
                            style: TextStyle(
                              color: Colors.red,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
      ),
    );
  }
}
