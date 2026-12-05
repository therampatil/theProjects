import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/config/supabase_config.dart';
import '../../../../core/services/location_service.dart';
import '../../domain/models/parking_spot.dart';
import 'parking_data_source.dart';

/// Supabase PostgreSQL implementation of [ParkingDataSource].
/// Aligned with the Parking Discovery MVP.
class SupabaseParkingDataSource implements ParkingDataSource {
  final Set<String> _savedSpotIds = {};
  RealtimeChannel? _realtimeChannel;
  StreamController<void>? _updatesController;

  @override
  Stream<void>? watchParkingUpdates() {
    final parkingClient = SupabaseConfig.parkingClient;
    if (parkingClient == null) return null;

    _updatesController ??= StreamController<void>.broadcast();

    try {
      if (_realtimeChannel == null) {
        _realtimeChannel = parkingClient.channel('public:authorities_realtime')
          ..onPostgresChanges(
            event: PostgresChangeEvent.all,
            schema: 'public',
            table: 'authorities',
            callback: (payload) {
              debugPrint('🔔 [Realtime] authorities table updated: ${payload.eventType}');
              _updatesController?.add(null);
            },
          )
          ..onPostgresChanges(
            event: PostgresChangeEvent.all,
            schema: 'public',
            table: 'authority_prices',
            callback: (payload) {
              debugPrint('🔔 [Realtime] authority_prices table updated: ${payload.eventType}');
              _updatesController?.add(null);
            },
          )
          ..subscribe();
        debugPrint('📡 [Realtime] Subscribed to authorities & authority_prices');
      }
    } catch (e) {
      debugPrint('Realtime subscription error: $e');
    }

    return _updatesController?.stream;
  }

  @override
  Future<List<ParkingSpot>> fetchNearbySpots({
    required double userLatitude,
    required double userLongitude,
    double? maxRadiusKm,
    String? searchQuery,
    bool? coveredOnly,
    bool? evOnly,
    bool? twoWheelerOnly,
    bool? carOnly,
  }) async {
    final parkingClient = SupabaseConfig.parkingClient;
    final driverClient = SupabaseConfig.driverClient;
    if (parkingClient == null) {
      throw Exception('Parking Supabase client is not connected');
    }

    try {
      // Query published and active parking facilities from Admin Panel 'authorities'
      var queryBuilder = parkingClient
          .from('authorities')
          .select('*, authority_prices(*), authority_media(*)')
          .eq('active', true)
          .or('status.eq.Published,status.eq.published');

      final hasSearch = searchQuery != null && searchQuery.trim().isNotEmpty;
      if (hasSearch) {
        final q = searchQuery.trim();
        queryBuilder = queryBuilder.or(
            'p_name.ilike.%$q%,name.ilike.%$q%,p_address.ilike.%$q%,address.ilike.%$q%,p_locality.ilike.%$q%,locality.ilike.%$q%,p_city.ilike.%$q%,city.ilike.%$q%,landmark.ilike.%$q%');
      }

      // Sync saved spots from driver app database for current user
      if (driverClient != null && driverClient.auth.currentUser != null) {
        try {
          final userId = driverClient.auth.currentUser!.id;
          final List<dynamic> savedRows = await driverClient
              .from('saved_parkings')
              .select('parking_spot_id')
              .eq('user_id', userId);
          _savedSpotIds.clear();
          for (final row in savedRows) {
            final spotId = row['parking_spot_id']?.toString();
            if (spotId != null) {
              _savedSpotIds.add(spotId);
            }
          }
        } catch (savedErr) {
          debugPrint('Error syncing saved_parkings: $savedErr');
        }
      }

      final List<dynamic> records = await queryBuilder;

      var spots = records.map((r) {
        final spot = ParkingSpot.fromJson(r as Map<String, dynamic>);
        final distance = LocationService.calculateDistanceKm(
          startLatitude: userLatitude,
          startLongitude: userLongitude,
          endLatitude: spot.latitude,
          endLongitude: spot.longitude,
        );
        final minutes = LocationService.estimateDrivingMinutes(distance);

        return spot.copyWith(
          distanceKm: double.parse(distance.toStringAsFixed(1)),
          estimatedMinutes: minutes,
          isSaved: _savedSpotIds.contains(spot.id),
        );
      }).toList();

      if (coveredOnly == true) {
        spots = spots.where((s) => s.isCovered).toList();
      }

      if (evOnly == true) {
        spots = spots.where((s) => s.hasEvCharging).toList();
      }

      if (twoWheelerOnly == true) {
        spots = spots.where((s) => s.hasTwoWheelerParking).toList();
      }

      if (carOnly == true) {
        spots = spots.where((s) => s.hasCarParking).toList();
      }

      // Sort by distance ascending from the target coordinates
      spots.sort((a, b) => a.distanceKm.compareTo(b.distanceKm));

      // Proximity filtering:
      // If user is searching specifically for an area (e.g. "JM Road"), show all matching spots in that searched area
      // If user is browsing without a search query, show only nearby spots within maxRadiusKm (e.g. 15 km)
      if (!hasSearch && maxRadiusKm != null && maxRadiusKm > 0) {
        return spots.where((s) => s.distanceKm <= maxRadiusKm).toList();
      }

      return spots;
    } catch (e) {
      debugPrint('Supabase fetchNearbySpots error: $e');
      rethrow;
    }
  }

  @override
  Future<ParkingSpot?> getSpotById(String spotId) async {
    final parkingClient = SupabaseConfig.parkingClient;
    if (parkingClient == null) return null;
    try {
      final res = await parkingClient
          .from('authorities')
          .select('*, authority_prices(*), authority_media(*)')
          .eq('id', spotId)
          .maybeSingle();
      if (res != null) {
        return ParkingSpot.fromJson(res);
      }
    } catch (e) {
      debugPrint('Supabase getSpotById error: $e');
    }
    return null;
  }

  @override
  Future<bool> toggleSavedSpot(String spotId) async {
    final driverClient = SupabaseConfig.driverClient;
    final isCurrentlySaved = _savedSpotIds.contains(spotId);

    if (isCurrentlySaved) {
      _savedSpotIds.remove(spotId);
    } else {
      _savedSpotIds.add(spotId);
    }

    if (driverClient != null && driverClient.auth.currentUser != null) {
      final userId = driverClient.auth.currentUser!.id;
      try {
        if (isCurrentlySaved) {
          await driverClient
              .from('saved_parkings')
              .delete()
              .eq('user_id', userId)
              .eq('parking_spot_id', spotId);
        } else {
          await driverClient.from('saved_parkings').upsert({
            'user_id': userId,
            'parking_spot_id': spotId,
          });
        }
      } catch (e) {
        debugPrint('Supabase toggleSavedSpot error: $e');
      }
    }

    return !isCurrentlySaved;
  }

  @override
  bool isSpotSaved(String spotId) => _savedSpotIds.contains(spotId);
}

