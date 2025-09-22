import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' as ll;
import '../controller/attendee_session_controller.dart';

class AttendeeSessionScreen extends StatelessWidget {
  const AttendeeSessionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(AttendeeSessionController());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Attendees'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        centerTitle: true,
      ),
      body: GetBuilder<AttendeeSessionController>(
        builder:
            (controller) => Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Expanded(
                    flex: 3,
                    child: Card(
                      elevation: 4,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: _OSMMap(controller: controller),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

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
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.deepPurple.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(
                                  Icons.location_on,
                                  color: Colors.deepPurple,
                                  size: 24,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      controller.checkpointName,
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black87,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      controller.checkpointAddress,
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Check-point: ${controller.checkpointLocation.latitude.toStringAsFixed(4)}, ${controller.checkpointLocation.longitude.toStringAsFixed(4)}',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey[500],
                                        fontStyle: FontStyle.italic,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      controller.demoUserLocationCoords,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.blue[600],
                                        fontStyle: FontStyle.italic,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          // Distance measurement display
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color:
                                  controller.isInsideRadius
                                      ? Colors.green.withOpacity(0.1)
                                      : Colors.orange.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color:
                                    controller.isInsideRadius
                                        ? Colors.green.withOpacity(0.3)
                                        : Colors.orange.withOpacity(0.3),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  controller.isInsideRadius
                                      ? Icons.check_circle
                                      : Icons.location_searching,
                                  size: 16,
                                  color:
                                      controller.isInsideRadius
                                          ? Colors.green
                                          : Colors.orange,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  controller.formattedDistance,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color:
                                        controller.isInsideRadius
                                            ? Colors.green[700]
                                            : Colors.orange[700],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  if (controller.buttonHint != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.orange.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Colors.orange.withOpacity(0.3),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.info_outline,
                            size: 16,
                            color: Colors.orange[700],
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              controller.buttonHint!,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.orange[700],
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  // Live Counter - only show when user is in range or checked in
                  if (controller.isInsideRadius || controller.isCheckedIn) ...[
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.blue.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.blue.withOpacity(0.3)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.people, color: Colors.blue[700], size: 20),
                          const SizedBox(width: 8),
                          Text(
                            'Currently here: ${controller.currentAttendees}',
                            style: TextStyle(
                              color: Colors.blue[700],
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  // Check-in status
                  if (controller.isCheckedIn) ...[
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.green.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.green.withOpacity(0.3),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: Colors.green,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Text(
                            'Successfully checked in!',
                            style: TextStyle(
                              color: Colors.green,
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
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

class _OSMMap extends StatelessWidget {
  final AttendeeSessionController controller;
  const _OSMMap({required this.controller});

  @override
  Widget build(BuildContext context) {
    final checkpointCenter = ll.LatLng(
      controller.checkpointLocation.latitude,
      controller.checkpointLocation.longitude,
    );

    // Use demo user location if real location is not available
    final userCenter =
        controller.userLocation != null
            ? ll.LatLng(
              controller.userLocation!.latitude,
              controller.userLocation!.longitude,
            )
            : const ll.LatLng(37.7759, -122.4184); // Demo user location

    // Calculate center point between user and checkpoint for better view
    final centerLat = (checkpointCenter.latitude + userCenter.latitude) / 2;
    final centerLng = (checkpointCenter.longitude + userCenter.longitude) / 2;
    final mapCenter = ll.LatLng(centerLat, centerLng);

    return Stack(
      children: [
        FlutterMap(
          options: MapOptions(
            initialCenter: mapCenter,
            initialZoom: 15,
            interactionOptions: const InteractionOptions(
              flags: InteractiveFlag.none, // Disable interaction
            ),
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.example.locationtracker',
              tileProvider: NetworkTileProvider(
                headers: {
                  'User-Agent':
                      'LocationTracker/1.0 (contact:ankitachowdhury017@gmail.com)',
                },
              ),
            ),
            // Checkpoint radius circle
            CircleLayer(
              circles: [
                CircleMarker(
                  point: checkpointCenter,
                  radius: controller.checkpointRadius,
                  useRadiusInMeter: true,
                  borderColor: Colors.deepPurple,
                  borderStrokeWidth: 2,
                  color: Colors.deepPurple.withOpacity(0.15),
                ),
              ],
            ),
            // Checkpoint marker
            MarkerLayer(
              markers: [
                Marker(
                  point: checkpointCenter,
                  width: 40,
                  height: 40,
                  alignment: Alignment.topCenter,
                  child: const Icon(
                    Icons.location_on,
                    color: Colors.red,
                    size: 40,
                  ),
                ),
              ],
            ),
            // User location marker (blue dot) - always show
            MarkerLayer(
              markers: [
                Marker(
                  point: userCenter,
                  width: 24,
                  height: 24,
                  alignment: Alignment.center,
                  child: Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color:
                          controller.isCheckedIn ? Colors.green : Colors.blue,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 3),
                      boxShadow:
                          controller.isCheckedIn
                              ? [
                                BoxShadow(
                                  color: Colors.green.withOpacity(0.5),
                                  blurRadius: 8,
                                  spreadRadius: 2,
                                ),
                              ]
                              : null,
                    ),
                    child:
                        controller.isCheckedIn
                            ? const Icon(
                              Icons.check,
                              color: Colors.white,
                              size: 14,
                            )
                            : null,
                  ),
                ),
              ],
            ),
            // Distance line between user and checkpoint - always show
            PolylineLayer(
              polylines: [
                Polyline(
                  points: [checkpointCenter, userCenter],
                  strokeWidth: 2.0,
                  color:
                      controller.isInsideRadius ? Colors.green : Colors.orange,
                ),
              ],
            ),
          ],
        ),
        // Distance measurement overlay - always show
        Positioned(
          top: 16,
          left: 16,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.9),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: controller.isInsideRadius ? Colors.green : Colors.orange,
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.straighten,
                  size: 16,
                  color:
                      controller.isInsideRadius ? Colors.green : Colors.orange,
                ),
                const SizedBox(width: 6),
                Text(
                  controller.formattedDistance,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color:
                        controller.isInsideRadius
                            ? Colors.green[700]
                            : Colors.orange[700],
                  ),
                ),
              ],
            ),
          ),
        ),
        // Check-in status indicator
        Positioned(
          top: 16,
          right: 16,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color:
                  controller.isCheckedIn
                      ? Colors.green.withOpacity(0.9)
                      : controller.isInsideRadius
                      ? Colors.blue.withOpacity(0.9)
                      : Colors.orange.withOpacity(0.9),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              controller.isCheckedIn
                  ? 'CHECKED IN'
                  : controller.isInsideRadius
                  ? 'IN RANGE'
                  : 'OUT OF RANGE',
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ),
        // Map attribution
        Positioned(
          right: 8,
          bottom: 8,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.8),
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Text(
              '© OpenStreetMap contributors',
              style: TextStyle(fontSize: 11),
            ),
          ),
        ),
      ],
    );
  }
}
