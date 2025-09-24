import 'package:cloud_firestore/cloud_firestore.dart';

class LocationData {
  final String deviceId;
  final double latitude;
  final double longitude;
  final DateTime createdOn;
  final double radiusInMeters;
  final Set<String> checkedInUsers;

  const LocationData({
    required this.deviceId,
    required this.latitude,
    required this.longitude,
    required this.createdOn,
    required this.radiusInMeters,
    this.checkedInUsers = const <String>{},
  });

  Map<String, dynamic> toMap() {
    return {
      'deviceId': deviceId,
      'latitude': latitude,
      'longitude': longitude,
      'createdOn': Timestamp.fromDate(createdOn),
      'radiusInMeters': radiusInMeters,
      'checkedInUsers': checkedInUsers.toList(),
    };
  }

  factory LocationData.fromMap(Map<String, dynamic> map) {
    return LocationData(
      deviceId: map['deviceId'] ?? '',
      latitude: (map['latitude'] ?? 0.0).toDouble(),
      longitude: (map['longitude'] ?? 0.0).toDouble(),
      createdOn: (map['createdOn'] as Timestamp).toDate(),
      radiusInMeters: (map['radiusInMeters'] ?? 0.0).toDouble(),
      checkedInUsers: Set<String>.from(
        (map['checkedInUsers'] ?? const <dynamic>[])
            .map((dynamic item) => item.toString())
            .toList(),
      ),
    );
  }

  LocationData copyWith({
    String? deviceId,
    double? latitude,
    double? longitude,
    DateTime? createdOn,
    double? radiusInMeters,
    Set<String>? checkedInUsers,
  }) {
    return LocationData(
      deviceId: deviceId ?? this.deviceId,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      createdOn: createdOn ?? this.createdOn,
      radiusInMeters: radiusInMeters ?? this.radiusInMeters,
      checkedInUsers: checkedInUsers ?? this.checkedInUsers,
    );
  }

  @override
  String toString() {
    return 'LocationData(deviceId: $deviceId, latitude: $latitude, longitude: $longitude, createdOn: $createdOn, radiusInMeters: $radiusInMeters, checkedInUsers: $checkedInUsers)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is LocationData &&
        other.deviceId == deviceId &&
        other.latitude == latitude &&
        other.longitude == longitude &&
        other.createdOn == createdOn &&
        other.radiusInMeters == radiusInMeters &&
        other.checkedInUsers.length == checkedInUsers.length &&
        other.checkedInUsers.containsAll(checkedInUsers);
  }

  @override
  int get hashCode {
    return deviceId.hashCode ^
        latitude.hashCode ^
        longitude.hashCode ^
        createdOn.hashCode ^
        radiusInMeters.hashCode ^
        checkedInUsers.hashCode;
  }
}
