import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/config/supabase_config.dart';
import '../../../../core/services/location_service.dart';
import '../../domain/models/parking_spot.dart';
import '../datasources/parking_data_source.dart';
import '../datasources/mock_parking_backend.dart';
import '../datasources/supabase_parking_data_source.dart';

final parkingDataSourceProvider = Provider<ParkingDataSource>((ref) {
  if (SupabaseConfig.isParkingInitialized && SupabaseConfig.parkingClient != null) {
    return SupabaseParkingDataSource();
  }
  return MockParkingBackendDataSource();
});

final parkingRepositoryProvider = Provider<ParkingRepository>((ref) {
  final dataSource = ref.watch(parkingDataSourceProvider);
  return ParkingRepository(dataSource);
});

class ParkingRepository {
  final ParkingDataSource _dataSource;

  ParkingRepository(this._dataSource);

  /// Fetch nearby parking spots ordered by proximity to the driver's location
  Future<List<ParkingSpot>> fetchParkingSpots({
    double? userLatitude,
    double? userLongitude,
    double? maxRadiusKm,
    String? searchQuery,
    bool? coveredOnly,
    bool? evOnly,
    bool? twoWheelerOnly,
    bool? carOnly,
  }) async {
    final lat = userLatitude ?? DriverLocation.defaultLocation.latitude;
    final lng = userLongitude ?? DriverLocation.defaultLocation.longitude;

    return await _dataSource.fetchNearbySpots(
      userLatitude: lat,
      userLongitude: lng,
      maxRadiusKm: maxRadiusKm,
      searchQuery: searchQuery,
      coveredOnly: coveredOnly,
      evOnly: evOnly,
      twoWheelerOnly: twoWheelerOnly,
      carOnly: carOnly,
    );
  }

  /// Fetch a single parking spot by ID
  Future<ParkingSpot?> getParkingSpotById(String id) async {
    return await _dataSource.getSpotById(id);
  }

  /// Toggle bookmark for a parking spot
  Future<bool> toggleSavedSpot(String spotId) async {
    return await _dataSource.toggleSavedSpot(spotId);
  }

  /// Check if a spot is currently saved
  bool isSpotSaved(String spotId) => _dataSource.isSpotSaved(spotId);

  /// Stream of database real-time updates for parking spaces
  Stream<void>? watchParkingUpdates() => _dataSource.watchParkingUpdates();
}
