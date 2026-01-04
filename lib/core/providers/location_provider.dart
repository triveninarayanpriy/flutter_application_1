import 'package:flutter/foundation.dart';
import 'dart:math';

class LocationData {
  final String name;
  final double? latitude;
  final double? longitude;
  final bool isAutoDetected;

  LocationData({
    required this.name,
    this.latitude,
    this.longitude,
    this.isAutoDetected = false,
  });

  LocationData copyWith({
    String? name,
    double? latitude,
    double? longitude,
    bool? isAutoDetected,
  }) {
    return LocationData(
      name: name ?? this.name,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      isAutoDetected: isAutoDetected ?? this.isAutoDetected,
    );
  }
}

class LocationProvider extends ChangeNotifier {
  LocationData _currentLocation = LocationData(
    name: 'Main Campus, NIT Patna',
    latitude: 25.6208,
    longitude: 84.1706,
    isAutoDetected: false,
  );

  LocationData get currentLocation => _currentLocation;
  String get currentLocationName => _currentLocation.name;
  bool get isAutoDetected => _currentLocation.isAutoDetected;

  // Common locations in NIT Patna
  final List<LocationData> commonLocations = [
    LocationData(
      name: 'Main Campus, NIT Patna',
      latitude: 25.6208,
      longitude: 84.1706,
    ),
    LocationData(
      name: 'Hostel 1, NIT Patna',
      latitude: 25.6215,
      longitude: 84.1710,
    ),
    LocationData(
      name: 'Hostel 2, NIT Patna',
      latitude: 25.6220,
      longitude: 84.1712,
    ),
    LocationData(
      name: 'ECE Building, NIT Patna',
      latitude: 25.6200,
      longitude: 84.1700,
    ),
    LocationData(
      name: 'Central Library, NIT Patna',
      latitude: 25.6210,
      longitude: 84.1708,
    ),
    LocationData(
      name: 'Computer Centre, NIT Patna',
      latitude: 25.6205,
      longitude: 84.1705,
    ),
    LocationData(
      name: 'Mechanical Building, NIT Patna',
      latitude: 25.6218,
      longitude: 84.1715,
    ),
    LocationData(
      name: 'Civil Building, NIT Patna',
      latitude: 25.6212,
      longitude: 84.1702,
    ),
    LocationData(
      name: 'SAC (Student Activity Centre)',
      latitude: 25.6207,
      longitude: 84.1709,
    ),
    LocationData(
      name: 'LHC (Lecture Hall Complex)',
      latitude: 25.6203,
      longitude: 84.1707,
    ),
  ];

  /// Set location manually from common locations
  void setManualLocation(LocationData location) {
    _currentLocation = location.copyWith(isAutoDetected: false);
    notifyListeners();
  }

  /// Set location from GPS auto-detection
  void setAutoDetectedLocation({
    required String name,
    required double latitude,
    required double longitude,
  }) {
    _currentLocation = LocationData(
      name: name,
      latitude: latitude,
      longitude: longitude,
      isAutoDetected: true,
    );
    notifyListeners();
  }

  /// Calculate distance between two coordinates (Haversine formula)
  double calculateDistance({
    required double lat1,
    required double lon1,
    required double lat2,
    required double lon2,
  }) {
    const double earthRadius = 6371; // km

    final dLat = _toRadians(lat2 - lat1);
    final dLon = _toRadians(lon2 - lon1);

    final a =
        sin(dLat / 2).abs() * sin(dLat / 2).abs() +
        cos(_toRadians(lat1)).abs() *
            cos(_toRadians(lat2)).abs() *
            sin(dLon / 2).abs() *
            sin(dLon / 2).abs();

    final c = 2 * asin(sqrt(a.clamp(0.0, 1.0)));

    return earthRadius * c;
  }

  double _toRadians(double degree) {
    return degree * 3.141592653589793 / 180;
  }

  /// Get formatted distance string
  String getFormattedDistance(double distanceInKm) {
    if (distanceInKm < 1) {
      return '${(distanceInKm * 1000).round()} m';
    }
    return '${distanceInKm.toStringAsFixed(1)} km';
  }
}
