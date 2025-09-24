import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/location_data.dart';

class FirebaseLocationService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static const String _collectionName = 'locations';

  /// Get a location object by device ID
  /// The checkedInUsers list can be lazy loaded or not loaded based on needs
  static Future<LocationData?> getLocationObject(String deviceId, {bool loadCheckedInUsers = true}) async {
    try {
      final doc = await _firestore
          .collection(_collectionName)
          .doc(deviceId)
          .get();

      if (!doc.exists) {
        return null;
      }

      final data = doc.data()!;
      
      if (loadCheckedInUsers) {
        return LocationData.fromMap(data);
      } else {
        // Return location data without loading checked-in users
        return LocationData(
          deviceId: data['deviceId'] ?? '',
          latitude: (data['latitude'] ?? 0.0).toDouble(),
          longitude: (data['longitude'] ?? 0.0).toDouble(),
          createdOn: (data['createdOn'] as Timestamp).toDate(),
          radiusInMeters: (data['radiusInMeters'] ?? 0.0).toDouble(),
          checkedInUsers: const <String>{}, // Empty set for lazy loading
        );
      }
    } catch (e) {
      print('Error getting location object: $e');
      return null;
    }
  }

  /// Check in a user to a location
  static Future<bool> checkInUser(String locationDeviceId, String userDeviceId) async {
    try {
      await _firestore
          .collection(_collectionName)
          .doc(locationDeviceId)
          .update({
        'checkedInUsers': FieldValue.arrayUnion([userDeviceId])
      });
      return true;
    } catch (e) {
      print('Error checking in user: $e');
      return false;
    }
  }

  /// Check out a user from a location
  static Future<bool> checkOutUser(String locationDeviceId, String userDeviceId) async {
    try {
      await _firestore
          .collection(_collectionName)
          .doc(locationDeviceId)
          .update({
        'checkedInUsers': FieldValue.arrayRemove([userDeviceId])
      });
      return true;
    } catch (e) {
      print('Error checking out user: $e');
      return false;
    }
  }

  /// Create a new location object (only one can be active at a time)
  static Future<bool> createLocation(LocationData locationData) async {
    try {
      // First, check if there's already an active location
      final existingLocations = await _firestore
          .collection(_collectionName)
          .get();
      
      if (existingLocations.docs.isNotEmpty) {
        // Deactivate all existing locations first
        for (var doc in existingLocations.docs) {
          await doc.reference.delete();
        }
      }
      
      // Now create the new location
      await _firestore
          .collection(_collectionName)
          .doc(locationData.deviceId)
          .set(locationData.toMap());
      return true;
    } catch (e) {
      print('Error creating location: $e');
      print('Error type: ${e.runtimeType}');
      if (e.toString().contains('FirebaseException')) {
        print('Firebase is not properly initialized or configured');
      }
      return false;
    }
  }

  /// Update an existing location object
  static Future<bool> updateLocation(LocationData locationData) async {
    try {
      await _firestore
          .collection(_collectionName)
          .doc(locationData.deviceId)
          .update(locationData.toMap());
      return true;
    } catch (e) {
      print('Error updating location: $e');
      return false;
    }
  }

  /// Delete a location object
  static Future<bool> deleteLocation(String deviceId) async {
    try {
      await _firestore
          .collection(_collectionName)
          .doc(deviceId)
          .delete();
      return true;
    } catch (e) {
      print('Error deleting location: $e');
      return false;
    }
  }

  /// Get all active locations (with optional filtering)
  static Future<List<LocationData>> getAllLocations({bool loadCheckedInUsers = false}) async {
    try {
      final querySnapshot = await _firestore
          .collection(_collectionName)
          .get();

      return querySnapshot.docs.map((doc) {
        final data = doc.data();
        if (loadCheckedInUsers) {
          return LocationData.fromMap(data);
        } else {
          return LocationData(
            deviceId: data['deviceId'] ?? '',
            latitude: (data['latitude'] ?? 0.0).toDouble(),
            longitude: (data['longitude'] ?? 0.0).toDouble(),
            createdOn: (data['createdOn'] as Timestamp).toDate(),
            radiusInMeters: (data['radiusInMeters'] ?? 0.0).toDouble(),
            checkedInUsers: const <String>{},
          );
        }
      }).toList();
    } catch (e) {
      print('Error getting all locations: $e');
      return [];
    }
  }

  /// Listen to real-time updates for a specific location
  static Stream<LocationData?> listenToLocation(String deviceId) {
    return _firestore
        .collection(_collectionName)
        .doc(deviceId)
        .snapshots()
        .map((doc) {
      if (!doc.exists) return null;
      return LocationData.fromMap(doc.data()!);
    });
  }

  /// Get checked-in users count for a location
  static Future<int> getCheckedInUsersCount(String deviceId) async {
    try {
      final doc = await _firestore
          .collection(_collectionName)
          .doc(deviceId)
          .get();
      
      if (!doc.exists) return 0;
      
      final data = doc.data()!;
      final checkedInUsers = data['checkedInUsers'] as List<dynamic>?;
      return checkedInUsers?.length ?? 0;
    } catch (e) {
      print('Error getting checked-in users count: $e');
      return 0;
    }
  }

  /// Get the single active location (only one can be active at a time)
  static Future<LocationData?> getActiveLocation() async {
    try {
      final querySnapshot = await _firestore
          .collection(_collectionName)
          .limit(1)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        final data = querySnapshot.docs.first.data();
        return LocationData.fromMap(data);
      }
      return null;
    } catch (e) {
      print('Error getting active location: $e');
      print('Error type: ${e.runtimeType}');
      if (e.toString().contains('FirebaseException')) {
        print('Firebase is not properly initialized or configured');
      }
      return null;
    }
  }

  /// Get all active locations for users to join (legacy method - kept for compatibility)
  static Future<List<LocationData>> getActiveLocations() async {
    final activeLocation = await getActiveLocation();
    return activeLocation != null ? [activeLocation] : [];
  }
}
