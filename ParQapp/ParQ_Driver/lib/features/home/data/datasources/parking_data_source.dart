import '../../domain/models/parking_spot.dart';

/// Abstract data source for parking discovery.
/// Does NOT include slot mutation or spot creation — those are admin-panel concerns.
abstract class ParkingDataSource {
  /// Fetch parking spots ordered by proximity to the driver's location
  Future<List<ParkingSpot>> fetchNearbySpots({
    required double userLatitude,
    required double userLongitude,
    double? maxRadiusKm,
    String? searchQuery,
    bool? coveredOnly,
    bool? evOnly,
    bool? twoWheelerOnly,
    bool? carOnly,
  });

  /// Fetch a single parking spot by its ID
  Future<ParkingSpot?> getSpotById(String spotId);

  /// Toggle bookmark / saved status for a parking spot
  Future<bool> toggleSavedSpot(String spotId);

  /// Check if a parking spot is saved
  bool isSpotSaved(String spotId);

  /// Stream that emits whenever parking spaces or pricing are updated in the database
  Stream<void>? watchParkingUpdates();
}
