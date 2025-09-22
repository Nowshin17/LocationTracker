import 'event_model.dart';
import 'package:latlong2/latlong.dart';

// Simple test to demonstrate the EventModel JSON functionality
void main() {
  // Test JSON serialization and deserialization
  testEventModelJson();
}

void testEventModelJson() {
  print('=== EventModel JSON Test ===');

  // Create a sample event
  final originalEvent = EventModel(
    eventLatLng: const LatLng(37.7749, -122.4194),
    radius: 75.0,
    timestamp: DateTime.parse('2024-01-15T10:30:00.000Z'),
    ownerDeviceId: 'device_12345_owner',
    livePeople: 34,
  );

  print('Original Event: $originalEvent');

  // Convert to JSON
  final json = originalEvent.toJson();
  print('\nEvent as JSON:');
  print('eventLatLng: ${json['eventLatLng']}');
  print('radius: ${json['radius']}');
  print('timestamp: ${json['timestamp']}');
  print('ownerDeviceId: ${json['ownerDeviceId']}');
  print('livePeople: ${json['livePeople']}');

  // Convert back from JSON
  final recreatedEvent = EventModel.fromJson(json);
  print('\nRecreated Event: $recreatedEvent');

  // Test equality
  print('\nEvents are equal: ${originalEvent == recreatedEvent}');

  // Test copyWith
  final updatedEvent = originalEvent.copyWith(livePeople: 50, radius: 100.0);
  print('\nUpdated Event: $updatedEvent');

  print('\n=== Test Complete ===');
}
