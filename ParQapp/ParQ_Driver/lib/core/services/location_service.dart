import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

class DriverLocation {
  final double latitude;
  final double longitude;
  final String locationName;
  final bool isGpsEnabled;

  const DriverLocation({
    required this.latitude,
    required this.longitude,
    required this.locationName,
    this.isGpsEnabled = false,
  });

  /// Default reference location: Somatane Phata, Pune
  static const DriverLocation defaultLocation = DriverLocation(
    latitude: 18.5626,
    longitude: 73.9168,
    locationName: 'Somatane Phata, Pune',
    isGpsEnabled: false,
  );
}

class LocationService {
  /// Request location permissions and retrieve current driver position.
  /// Gracefully falls back to default Somatane Phata coordinates if permission is denied or GPS is disabled.
  static Future<DriverLocation> getCurrentDriverLocation() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        debugPrint('[LocationService] Location services disabled. Using Somatane Phata.');
        return DriverLocation.defaultLocation;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          debugPrint('[LocationService] Location permission denied. Using Somatane Phata.');
          return DriverLocation.defaultLocation;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        debugPrint('[LocationService] Location permission denied forever. Using Somatane Phata.');
        return DriverLocation.defaultLocation;
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium,
        timeLimit: const Duration(seconds: 4),
      );

      return DriverLocation(
        latitude: position.latitude,
        longitude: position.longitude,
        locationName: 'Current Location (GPS)',
        isGpsEnabled: true,
      );
    } catch (e) {
      debugPrint('[LocationService] Exception: $e. Falling back to default coordinates.');
      return DriverLocation.defaultLocation;
    }
  }

  /// Calculate distance in Kilometers between driver and a parking spot using geodesic formula
  static double calculateDistanceKm({
    required double startLatitude,
    required double startLongitude,
    required double endLatitude,
    required double endLongitude,
  }) {
    final distanceInMeters = Geolocator.distanceBetween(
      startLatitude,
      startLongitude,
      endLatitude,
      endLongitude,
    );
    return distanceInMeters / 1000.0;
  }

  /// Calculate estimated driving time in minutes assuming urban traffic (~25 km/h)
  static int estimateDrivingMinutes(double distanceKm) {
    if (distanceKm <= 0.3) return 2;
    // Average 25 km/h in city traffic => minutes = (km / 25) * 60 + 1 min buffer
    final minutes = ((distanceKm / 25.0) * 60.0).round() + 1;
    return minutes < 2 ? 2 : minutes;
  }
}
