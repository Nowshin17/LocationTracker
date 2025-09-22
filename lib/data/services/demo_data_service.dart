import '../models/event_model.dart';

class DemoDataService {
  // Demo event data in JSON format
  static const Map<String, dynamic> demoEventJson = {
    'eventLatLng': {'latitude': 37.7749, 'longitude': -122.4194},
    'radius': 75.0,
    'timestamp': '2024-01-15T10:30:00.000Z',
    'ownerDeviceId': 'device_12345_owner',
    'livePeople': 34,
  };

  // Additional demo events for variety
  static const List<Map<String, dynamic>> demoEventsList = [
    {
      'eventLatLng': {'latitude': 37.7849, 'longitude': -122.4094},
      'radius': 50.0,
      'timestamp': '2024-01-15T14:20:00.000Z',
      'ownerDeviceId': 'device_67890_owner',
      'livePeople': 28,
    },
    {
      'eventLatLng': {'latitude': 37.7649, 'longitude': -122.4294},
      'radius': 100.0,
      'timestamp': '2024-01-15T16:45:00.000Z',
      'ownerDeviceId': 'device_11111_owner',
      'livePeople': 42,
    },
    {
      'eventLatLng': {'latitude': 37.7549, 'longitude': -122.4394},
      'radius': 60.0,
      'timestamp': '2024-01-15T18:15:00.000Z',
      'ownerDeviceId': 'device_22222_owner',
      'livePeople': 19,
    },
  ];

  // Get the main demo event
  static EventModel getDemoEvent() {
    return EventModel.fromJson(demoEventJson);
  }

  // Get all demo events
  static List<EventModel> getAllDemoEvents() {
    return demoEventsList.map((json) => EventModel.fromJson(json)).toList();
  }

  // Get a random demo event
  static EventModel getRandomDemoEvent() {
    final randomIndex =
        DateTime.now().millisecondsSinceEpoch % demoEventsList.length;
    return EventModel.fromJson(demoEventsList[randomIndex]);
  }

  // Simulate live people count changes
  static int getSimulatedLivePeopleCount(int baseCount) {
    final random = DateTime.now().millisecondsSinceEpoch % 5;
    switch (random) {
      case 0:
        return baseCount + 1;
      case 1:
        return baseCount - 1;
      case 2:
        return baseCount + 2;
      case 3:
        return baseCount - 2;
      default:
        return baseCount;
    }
  }

  // Get demo event with updated live people count
  static EventModel getDemoEventWithUpdatedCount() {
    final baseEvent = getDemoEvent();
    final updatedCount = getSimulatedLivePeopleCount(baseEvent.livePeople);
    return baseEvent.copyWith(livePeople: updatedCount);
  }
}
