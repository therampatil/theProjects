import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/location_service.dart';
import '../../data/repositories/parking_repository.dart';
import '../../domain/models/parking_spot.dart';

enum ParkingFilter { all, car, twoWheeler, covered, evCharging }

class HomeState {
  final bool isLoading;
  final List<ParkingSpot> spots;
  final String searchQuery;
  final ParkingFilter selectedFilter;
  final String userLocation;
  final double userLatitude;
  final double userLongitude;
  final bool isGpsActive;
  final double? maxRadiusKm;
  final String weatherNotice;
  final String? errorMessage;

  const HomeState({
    this.isLoading = false,
    this.spots = const [],
    this.searchQuery = '',
    this.selectedFilter = ParkingFilter.all,
    this.userLocation = 'Somatane Phata, Pune',
    this.userLatitude = 18.5626,
    this.userLongitude = 73.9168,
    this.isGpsActive = false,
    this.maxRadiusKm = 15.0, // Default 15km nearby radius cutoff
    this.weatherNotice = 'Rain expected — covered parking recommended',
    this.errorMessage,
  });

  HomeState copyWith({
    bool? isLoading,
    List<ParkingSpot>? spots,
    String? searchQuery,
    ParkingFilter? selectedFilter,
    String? userLocation,
    double? userLatitude,
    double? userLongitude,
    bool? isGpsActive,
    double? maxRadiusKm,
    String? weatherNotice,
    String? errorMessage,
  }) {
    return HomeState(
      isLoading: isLoading ?? this.isLoading,
      spots: spots ?? this.spots,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedFilter: selectedFilter ?? this.selectedFilter,
      userLocation: userLocation ?? this.userLocation,
      userLatitude: userLatitude ?? this.userLatitude,
      userLongitude: userLongitude ?? this.userLongitude,
      isGpsActive: isGpsActive ?? this.isGpsActive,
      maxRadiusKm: maxRadiusKm ?? this.maxRadiusKm,
      weatherNotice: weatherNotice ?? this.weatherNotice,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

/// Provider for holding the currently selected parking spot for details view
final selectedParkingSpotProvider = StateProvider<ParkingSpot?>((ref) => null);

/// Provider for HomeController
final homeControllerProvider =
    StateNotifierProvider<HomeController, HomeState>((ref) {
  final repository = ref.watch(parkingRepositoryProvider);
  return HomeController(repository);
});

class HomeController extends StateNotifier<HomeState> {
  final ParkingRepository _repository;
  StreamSubscription<void>? _realtimeSubscription;

  HomeController(this._repository) : super(const HomeState()) {
    initLocationAndLoadSpots();
    _subscribeToRealtime();
  }

  void _subscribeToRealtime() {
    _realtimeSubscription?.cancel();
    _realtimeSubscription = _repository.watchParkingUpdates()?.listen((_) {
      loadSpots(isBackgroundSync: true);
    });
  }

  /// Initialize driver location using GPS or fallback Somatane Phata coordinates,
  /// then fetch parking spots ordered by proximity.
  Future<void> initLocationAndLoadSpots() async {
    state = state.copyWith(isLoading: true);
    try {
      final loc = await LocationService.getCurrentDriverLocation();
      state = state.copyWith(
        userLatitude: loc.latitude,
        userLongitude: loc.longitude,
        userLocation: loc.locationName,
        isGpsActive: loc.isGpsEnabled,
      );
    } catch (_) {
      // Keep default Somatane Phata
    }
    await loadSpots();
  }

  /// Refresh driver position via GPS and recalculate distances
  Future<void> refreshLocation() async {
    try {
      final loc = await LocationService.getCurrentDriverLocation();
      state = state.copyWith(
        userLatitude: loc.latitude,
        userLongitude: loc.longitude,
        userLocation: loc.locationName,
        isGpsActive: loc.isGpsEnabled,
      );
      await loadSpots();
    } catch (_) {
      await loadSpots();
    }
  }

  /// Fetch spots sorted by proximity to driver coordinates
  Future<void> loadSpots({bool isBackgroundSync = false}) async {
    if (!isBackgroundSync) {
      state = state.copyWith(isLoading: true, errorMessage: null);
    }
    try {
      final spots = await _repository.fetchParkingSpots(
        userLatitude: state.userLatitude,
        userLongitude: state.userLongitude,
        maxRadiusKm: state.maxRadiusKm,
        searchQuery: state.searchQuery,
        coveredOnly: state.selectedFilter == ParkingFilter.covered,
        evOnly: state.selectedFilter == ParkingFilter.evCharging,
        twoWheelerOnly: state.selectedFilter == ParkingFilter.twoWheeler,
        carOnly: state.selectedFilter == ParkingFilter.car,
      );
      state = state.copyWith(isLoading: false, spots: spots);
    } catch (e) {
      if (!isBackgroundSync) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: 'Failed to load parking spots: $e',
        );
      }
    }
  }

  void onSearchChanged(String query) {
    state = state.copyWith(searchQuery: query);
    loadSpots();
  }

  void setFilter(ParkingFilter filter) {
    state = state.copyWith(selectedFilter: filter);
    loadSpots();
  }

  void setMaxRadius(double? radiusKm) {
    state = state.copyWith(maxRadiusKm: radiusKm);
    loadSpots();
  }

  Future<void> toggleBookmark(String spotId) async {
    final isSaved = await _repository.toggleSavedSpot(spotId);
    final updatedList = state.spots.map((s) {
      if (s.id == spotId) {
        return s.copyWith(isSaved: isSaved);
      }
      return s;
    }).toList();
    state = state.copyWith(spots: updatedList);
  }

  /// Update location name and coordinates (e.g. when changing location or testing areas)
  void setLocation(
    String newLocation, {
    double? latitude,
    double? longitude,
  }) {
    state = state.copyWith(
      userLocation: newLocation,
      userLatitude: latitude ?? state.userLatitude,
      userLongitude: longitude ?? state.userLongitude,
    );
    loadSpots();
  }

  @override
  void dispose() {
    _realtimeSubscription?.cancel();
    super.dispose();
  }
}
