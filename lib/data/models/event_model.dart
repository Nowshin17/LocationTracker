import 'package:latlong2/latlong.dart';

class EventModel {
  final LatLng eventLatLng;
  final double radius;
  final DateTime timestamp;
  final String ownerDeviceId;
  final int livePeople;

  EventModel({
    required this.eventLatLng,
    required this.radius,
    required this.timestamp,
    required this.ownerDeviceId,
    required this.livePeople,
  });

  // Factory constructor to create EventModel from JSON
  factory EventModel.fromJson(Map<String, dynamic> json) {
    return EventModel(
      eventLatLng: LatLng(
        json['eventLatLng']['latitude'] as double,
        json['eventLatLng']['longitude'] as double,
      ),
      radius: (json['radius'] as num).toDouble(),
      timestamp: DateTime.parse(json['timestamp'] as String),
      ownerDeviceId: json['ownerDeviceId'] as String,
      livePeople: json['livePeople'] as int,
    );
  }

  // Method to convert EventModel to JSON
  Map<String, dynamic> toJson() {
    return {
      'eventLatLng': {
        'latitude': eventLatLng.latitude,
        'longitude': eventLatLng.longitude,
      },
      'radius': radius,
      'timestamp': timestamp.toIso8601String(),
      'ownerDeviceId': ownerDeviceId,
      'livePeople': livePeople,
    };
  }

  // Copy with method for updating specific fields
  EventModel copyWith({
    LatLng? eventLatLng,
    double? radius,
    DateTime? timestamp,
    String? ownerDeviceId,
    int? livePeople,
  }) {
    return EventModel(
      eventLatLng: eventLatLng ?? this.eventLatLng,
      radius: radius ?? this.radius,
      timestamp: timestamp ?? this.timestamp,
      ownerDeviceId: ownerDeviceId ?? this.ownerDeviceId,
      livePeople: livePeople ?? this.livePeople,
    );
  }

  @override
  String toString() {
    return 'EventModel(eventLatLng: $eventLatLng, radius: $radius, timestamp: $timestamp, ownerDeviceId: $ownerDeviceId, livePeople: $livePeople)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is EventModel &&
        other.eventLatLng == eventLatLng &&
        other.radius == radius &&
        other.timestamp == timestamp &&
        other.ownerDeviceId == ownerDeviceId &&
        other.livePeople == livePeople;
  }

  @override
  int get hashCode {
    return eventLatLng.hashCode ^
        radius.hashCode ^
        timestamp.hashCode ^
        ownerDeviceId.hashCode ^
        livePeople.hashCode;
  }
}
