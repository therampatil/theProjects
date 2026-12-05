import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import '../../../home/domain/models/parking_spot.dart';
import '../../../home/presentation/controllers/home_controller.dart';
import '../../../bookings/presentation/controllers/booking_controller.dart';

class MapScreen extends ConsumerStatefulWidget {
  final ParkingSpot? destinationSpot;

  const MapScreen({super.key, this.destinationSpot});

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen>
    with TickerProviderStateMixin {
  final MapController _mapController = MapController();
  bool _isMapReady = false;

  // Navigation State
  bool _isNavigating = true;
  bool _isSimulating = true;
  bool _autoFollow = true;
  double _currentSpeedKmh = 36.0;

  // Real GPS & Location
  LatLng _driverPosition = const LatLng(18.5580, 73.8990); // Near Kalyani Nagar/Viman Nagar, Pune
  double _driverBearing = 45.0; // Degrees (0 = North, 90 = East)
  StreamSubscription<Position>? _positionStream;

  // Selected Parking Destination
  ParkingSpot? _targetSpot;

  // Route & Waypoints
  List<LatLng> _routePoints = [];
  int _currentWaypointIndex = 0;
  Timer? _simulationTimer;

  // Pulse Animation for Driver Puck
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  // Maneuvers
  String _currentManeuverText = 'Head towards Airport Road';
  String _currentManeuverDistance = '250 m';
  IconData _currentManeuverIcon = Icons.navigation_rounded;

  @override
  void initState() {
    super.initState();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.8, end: 1.4).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // Initial route setup
    _initDestinationAndRoute();
    _startDriverEngine();
  }

  @override
  void dispose() {
    _simulationTimer?.cancel();
    _positionStream?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  void _initDestinationAndRoute() {
    final homeState = ref.read(homeControllerProvider);
    final selectedFromProvider = ref.read(selectedParkingSpotProvider);

    _targetSpot = widget.destinationSpot ??
        selectedFromProvider ??
        (homeState.spots.isNotEmpty ? homeState.spots.first : null);

    final destLat = _targetSpot?.latitude ?? 18.5626;
    final destLng = _targetSpot?.longitude ?? 73.9168;
    final dest = LatLng(destLat, destLng);

    // Build realistic street route connecting driver to destination in Pune
    _routePoints = _generateRoadRoute(_driverPosition, dest);
    _currentWaypointIndex = 0;

    if (mounted) setState(() {});

    // Center map on driver and route
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_isMapReady) {
        try {
          _mapController.move(_driverPosition, 16.5);
        } catch (_) {}
      }
    });
  }

  /// Generates a realistic street waypoint route between origin and destination
  List<LatLng> _generateRoadRoute(LatLng start, LatLng end) {
    // Generate realistic corner and street checkpoints between points
    final List<LatLng> points = [];
    points.add(start);

    final dLat = end.latitude - start.latitude;
    final dLng = end.longitude - start.longitude;

    // Intermediate turning waypoints mimicking Pune street grid
    points.add(LatLng(start.latitude + dLat * 0.15, start.longitude + dLng * 0.05));
    points.add(LatLng(start.latitude + dLat * 0.28, start.longitude + dLng * 0.30)); // 1st turn
    points.add(LatLng(start.latitude + dLat * 0.45, start.longitude + dLng * 0.35));
    points.add(LatLng(start.latitude + dLat * 0.60, start.longitude + dLng * 0.55)); // 2nd turn
    points.add(LatLng(start.latitude + dLat * 0.75, start.longitude + dLng * 0.80)); // Main road
    points.add(LatLng(start.latitude + dLat * 0.90, start.longitude + dLng * 0.95)); // Gate turn
    points.add(end); // Destination

    return points;
  }

  void _startDriverEngine() {
    if (_isSimulating) {
      _startSimulation();
    } else {
      _startLiveGpsTracking();
    }
  }

  /// Smoothly moves driver car along road waypoints with realistic speed & bearing
  void _startSimulation() {
    _simulationTimer?.cancel();
    _simulationTimer = Timer.periodic(const Duration(milliseconds: 70), (timer) {
      if (!mounted || !_isSimulating || _routePoints.length < 2) return;

      if (_currentWaypointIndex >= _routePoints.length - 1) {
        // Destination arrived! Loop smoothly or pause
        setState(() {
          _currentManeuverText = 'Arrived at ${_targetSpot?.name ?? 'Parking Gate'}';
          _currentManeuverDistance = '0 m';
          _currentManeuverIcon = Icons.check_circle_rounded;
          _currentSpeedKmh = 0.0;
        });
        _simulationTimer?.cancel();
        return;
      }

      final currentTarget = _routePoints[_currentWaypointIndex + 1];
      final currLat = _driverPosition.latitude;
      final currLng = _driverPosition.longitude;

      // Small step vector towards waypoint
      const step = 0.00008; // ~35 km/h simulation step
      final deltaLat = currentTarget.latitude - currLat;
      final deltaLng = currentTarget.longitude - currLng;
      final distanceToTarget = sqrt(deltaLat * deltaLat + deltaLng * deltaLng);

      if (distanceToTarget < 0.00005 || distanceToTarget < step * 1.5) {
        // Reached waypoint, advance to next
        _currentWaypointIndex++;
        _updateManeuverInstruction();
      } else {
        final ratio = (step / distanceToTarget).clamp(0.0, 1.0);
        final nextLat = currLat + deltaLat * ratio;
        final nextLng = currLng + deltaLng * ratio;

        // Calculate vehicle heading/bearing angle
        final bearing = _calculateBearing(
          LatLng(currLat, currLng),
          LatLng(nextLat, nextLng),
        );

        setState(() {
          _driverPosition = LatLng(nextLat, nextLng);
          _driverBearing = bearing;
          _currentSpeedKmh = 38.0 + (sin(timer.tick * 0.1) * 6.0); // Slight natural variance
        });

        // Auto follow camera if locked
        if (_autoFollow && _isMapReady) {
          try {
            _mapController.move(_driverPosition, _mapController.camera.zoom);
          } catch (_) {}
        }
      }
    });
  }

  void _updateManeuverInstruction() {
    final totalWp = _routePoints.length;
    final remainingWp = totalWp - _currentWaypointIndex;

    if (remainingWp > 4) {
      _currentManeuverText = 'In 200m, Turn Right onto Nagar Road';
      _currentManeuverDistance = '200 m';
      _currentManeuverIcon = Icons.turn_right_rounded;
    } else if (remainingWp > 2) {
      _currentManeuverText = 'Keep Left towards Parking Entry Ramp';
      _currentManeuverDistance = '120 m';
      _currentManeuverIcon = Icons.turn_left_rounded;
    } else {
      _currentManeuverText = 'Arriving at Parking Boom Barrier';
      _currentManeuverDistance = '40 m';
      _currentManeuverIcon = Icons.arrow_upward_rounded;
    }
  }

  /// Calculates bearing angle (0 - 360 deg) between two coordinates
  double _calculateBearing(LatLng start, LatLng end) {
    final lat1 = start.latitude * (pi / 180.0);
    final lng1 = start.longitude * (pi / 180.0);
    final lat2 = end.latitude * (pi / 180.0);
    final lng2 = end.longitude * (pi / 180.0);

    final dLng = lng2 - lng1;
    final y = sin(dLng) * cos(lat2);
    final x = cos(lat1) * sin(lat2) - sin(lat1) * cos(lat2) * cos(dLng);

    final bearingRad = atan2(y, x);
    final bearingDeg = (bearingRad * (180.0 / pi) + 360.0) % 360.0;
    return bearingDeg;
  }

  /// Connects to real hardware GPS via Geolocator
  Future<void> _startLiveGpsTracking() async {
    _simulationTimer?.cancel();

    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.whileInUse ||
          permission == LocationPermission.always) {
        final pos = await Geolocator.getCurrentPosition();
        setState(() {
          _driverPosition = LatLng(pos.latitude, pos.longitude);
          _driverBearing = pos.heading;
        });

        _positionStream = Geolocator.getPositionStream(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            distanceFilter: 3,
          ),
        ).listen((Position position) {
          if (!mounted) return;
          final newPos = LatLng(position.latitude, position.longitude);
          final bearing = position.heading != 0.0
              ? position.heading
              : _calculateBearing(_driverPosition, newPos);

          setState(() {
            _driverPosition = newPos;
            _driverBearing = bearing;
            _currentSpeedKmh = (position.speed * 3.6).clamp(0.0, 120.0);
          });

          if (_autoFollow && _isMapReady) {
            try {
              _mapController.move(_driverPosition, _mapController.camera.zoom);
            } catch (_) {}
          }
        });
      }
    } catch (e) {
      debugPrint('Real GPS error, staying in simulation: $e');
    }
  }

  void _recenterOnDriver() {
    setState(() {
      _autoFollow = true;
    });
    if (_isMapReady) {
      try {
        _mapController.move(_driverPosition, 17.0);
      } catch (_) {}
    }
  }

  void _selectNewDestination(ParkingSpot spot) {
    setState(() {
      _targetSpot = spot;
      _initDestinationAndRoute();
      _startDriverEngine();
    });
  }

  @override
  Widget build(BuildContext context) {
    final homeState = ref.watch(homeControllerProvider);
    final confirmedBooking = ref.watch(confirmedBookingProvider);
    final allSpots = homeState.spots;
    final destLat = _targetSpot?.latitude ?? 18.5626;
    final destLng = _targetSpot?.longitude ?? 73.9168;

    final bool hasActiveTicket = confirmedBooking != null &&
        (confirmedBooking.parkingSpotId == _targetSpot?.id ||
            confirmedBooking.parkingSpotName.toLowerCase() ==
                (_targetSpot?.name ?? '').toLowerCase());

    return Scaffold(
      backgroundColor: const Color(0xFF10171D),
      body: Stack(
        children: [
          // 1. Interactive Real-World Map Layer (Dark CartoDB Matter High-Res Tiles)
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _driverPosition,
              initialZoom: 16.5,
              minZoom: 12.0,
              maxZoom: 19.0,
              onMapReady: () {
                _isMapReady = true;
                try {
                  _mapController.move(_driverPosition, 16.5);
                } catch (_) {}
              },
              onPositionChanged: (camera, hasGesture) {
                if (hasGesture && _autoFollow) {
                  setState(() => _autoFollow = false);
                }
              },
            ),
            children: [
              // High performance clean vector-styled dark matter raster tiles
              TileLayer(
                urlTemplate:
                    'https://{s}.basemaps.cartocdn.com/rastertiles/dark_all/{z}/{x}/{y}.png',
                subdomains: const ['a', 'b', 'c', 'd'],
                userAgentPackageName: 'com.parq.driver',
                maxZoom: 19,
              ),

              // Route Polyline (Glowing Neon Google Navigation Style)
              if (_routePoints.length >= 2)
                PolylineLayer(
                  polylines: [
                    // Outer Glow / Border Line
                    Polyline(
                      points: _routePoints,
                      strokeWidth: 8.5,
                      color: const Color(0xFF007799).withOpacity(0.45),
                    ),
                    // Primary Vibrant Navigation Route
                    Polyline(
                      points: _routePoints,
                      strokeWidth: 5.5,
                      color: const Color(0xFF00E5FF),
                    ),
                  ],
                ),

              // Markers Layer (Destination Spot + Nearby Spots + Live Moving Driver Car)
              MarkerLayer(
                markers: [
                  // 1. Other Parking Spots in the Area
                  for (final spot in allSpots)
                    if (spot.id != _targetSpot?.id)
                      Marker(
                        point: LatLng(spot.latitude, spot.longitude),
                        width: 44,
                        height: 44,
                        child: GestureDetector(
                          onTap: () => _selectNewDestination(spot),
                          child: Container(
                            decoration: BoxDecoration(
                              color: const Color(0xFF222F3E),
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white70, width: 2),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.4),
                                  blurRadius: 6,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: const Center(
                              child: Text(
                                'P',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),

                  // 2. Destination Parking Spot Marker
                  Marker(
                    point: LatLng(destLat, destLng),
                    width: 65,
                    height: 75,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFF00E5FF),
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF00E5FF).withOpacity(0.5),
                                blurRadius: 10,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.local_parking_rounded,
                                  color: Colors.black, size: 14),
                              const SizedBox(width: 3),
                              Text(
                                _targetSpot != null
                                    ? (_targetSpot!.name.length > 10
                                        ? '${_targetSpot!.name.substring(0, 10)}...'
                                        : _targetSpot!.name)
                                    : 'Gate',
                                style: const TextStyle(
                                  color: Colors.black,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.location_on_rounded,
                          color: Color(0xFF00E5FF),
                          size: 38,
                          shadows: [
                            Shadow(color: Colors.black54, blurRadius: 8),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // 3. Live Moving Driver Vehicle Marker (With Heading Rotation & Pulse Wave)
                  Marker(
                    point: _driverPosition,
                    width: 72,
                    height: 72,
                    child: Center(
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          // Outer Radar Pulsing Ring
                          AnimatedBuilder(
                            animation: _pulseAnimation,
                            builder: (context, child) {
                              return Container(
                                width: 56 * _pulseAnimation.value,
                                height: 56 * _pulseAnimation.value,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: const Color(0xFF00E5FF).withOpacity(
                                    (0.4 / _pulseAnimation.value).clamp(0.0, 0.4),
                                  ),
                                ),
                              );
                            },
                          ),

                          // Inner Accuracy Disc
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: const Color(0xFF10171D),
                              border: Border.all(
                                color: const Color(0xFF00E5FF),
                                width: 2.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF00E5FF).withOpacity(0.5),
                                  blurRadius: 12,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                          ),

                          // Rotated Driver Vehicle Heading Arrow / Car Puck
                          Transform.rotate(
                            angle: _driverBearing * (pi / 180.0),
                            child: Container(
                              width: 28,
                              height: 28,
                              decoration: const BoxDecoration(
                                color: Color(0xFF00E5FF),
                                shape: BoxShape.circle,
                              ),
                              child: const Center(
                                child: Icon(
                                  Icons.navigation_rounded,
                                  color: Colors.black,
                                  size: 18,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),

          // 2. Google Maps Navigation Header (Dark Green / Cyan Turn-by-Turn Guidance Banner)
          if (_isNavigating)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: SafeArea(
                bottom: false,
                child: Container(
                  margin:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1B2836).withOpacity(0.96),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: const Color(0xFF00E5FF).withOpacity(0.35),
                      width: 1.2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.45),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      // Back Button if screen was opened via push
                      if (Navigator.of(context).canPop()) ...[
                        GestureDetector(
                          onTap: () => Navigator.of(context).pop(),
                          child: Container(
                            width: 44,
                            height: 48,
                            margin: const EdgeInsets.only(right: 10),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.12),
                              ),
                            ),
                            child: const Icon(
                              Icons.arrow_back_ios_new_rounded,
                              color: Colors.white,
                              size: 18,
                            ),
                          ),
                        ),
                      ],

                      // Maneuver Turn Arrow Icon Box
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: const Color(0xFF00E5FF),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(
                          _currentManeuverIcon,
                          color: Colors.black,
                          size: 30,
                        ),
                      ),
                      const SizedBox(width: 14),

                      // Distance & Instruction Text
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _currentManeuverDistance,
                              style: const TextStyle(
                                color: Color(0xFF00E5FF),
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.2,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _currentManeuverText,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),

                      // Re-center Icon button if map was panned away
                      if (!_autoFollow)
                        GestureDetector(
                          onTap: _recenterOnDriver,
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: const Color(0xFF00E5FF).withOpacity(0.2),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: const Color(0xFF00E5FF),
                                width: 1.5,
                              ),
                            ),
                            child: const Icon(
                              Icons.gps_fixed_rounded,
                              color: Color(0xFF00E5FF),
                              size: 18,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),

          // 3. Floating Action Controls (Simulation Toggle, Re-center, Zoom)
          Positioned(
            right: 14,
            bottom: 300,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Simulation Drive Toggle (Test Live Movement)
                FloatingActionButton.small(
                  heroTag: 'sim_toggle',
                  backgroundColor: _isSimulating
                      ? const Color(0xFF00E5FF)
                      : const Color(0xFF222F3E),
                  foregroundColor:
                      _isSimulating ? Colors.black : Colors.white,
                  onPressed: () {
                    setState(() {
                      _isSimulating = !_isSimulating;
                      // If arrived at end of route, restart simulation from origin
                      if (_isSimulating &&
                          _currentWaypointIndex >= _routePoints.length - 1) {
                        _currentWaypointIndex = 0;
                        if (_routePoints.isNotEmpty) {
                          _driverPosition = _routePoints.first;
                        }
                      }
                      _startDriverEngine();
                    });
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          _isSimulating
                              ? '🚗 Drive Simulation Active: Car moving live along route'
                              : '📡 Real GPS Mode Active: Tracking physical device location',
                        ),
                        duration: const Duration(seconds: 2),
                        backgroundColor: Colors.teal.shade800,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                  tooltip: 'Toggle Drive Simulation',
                  child: Icon(
                    _isSimulating
                        ? Icons.play_arrow_rounded
                        : Icons.location_searching_rounded,
                  ),
                ),

                const SizedBox(height: 10),

                // Re-center on Driver Camera
                FloatingActionButton.small(
                  heroTag: 'recenter_cam',
                  backgroundColor: _autoFollow
                      ? const Color(0xFF00E5FF)
                      : const Color(0xFF222F3E),
                  foregroundColor: _autoFollow ? Colors.black : Colors.white,
                  onPressed: _recenterOnDriver,
                  tooltip: 'Re-center on vehicle',
                  child: const Icon(Icons.my_location_rounded),
                ),

                const SizedBox(height: 10),

                // Zoom In
                FloatingActionButton.small(
                  heroTag: 'zoom_in',
                  backgroundColor: const Color(0xFF222F3E),
                  foregroundColor: Colors.white,
                  onPressed: () {
                    if (_isMapReady) {
                      try {
                        final newZoom = (_mapController.camera.zoom + 1.0)
                            .clamp(12.0, 19.0);
                        _mapController.move(_driverPosition, newZoom);
                      } catch (_) {}
                    }
                  },
                  child: const Icon(Icons.add),
                ),

                const SizedBox(height: 8),

                // Zoom Out
                FloatingActionButton.small(
                  heroTag: 'zoom_out',
                  backgroundColor: const Color(0xFF222F3E),
                  foregroundColor: Colors.white,
                  onPressed: () {
                    if (_isMapReady) {
                      try {
                        final newZoom = (_mapController.camera.zoom - 1.0)
                            .clamp(12.0, 19.0);
                        _mapController.move(_driverPosition, newZoom);
                      } catch (_) {}
                    }
                  },
                  child: const Icon(Icons.remove),
                ),
              ],
            ),
          ),

          // 4. Google Maps Style Bottom Navigation Card (ETA, Distance, Speed, Get Ticket)
          Positioned(
            bottom: 104,
            left: 14,
            right: 14,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
              decoration: BoxDecoration(
                color: const Color(0xFF1B2836).withOpacity(0.96),
                borderRadius: BorderRadius.circular(26),
                border: Border.all(
                  color: Colors.white.withOpacity(0.14),
                  width: 1.2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.5),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top Stats: Duration, Distance, Arrival Time
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          // Bold Green Duration
                          Text(
                            '${_targetSpot?.estimatedMinutes ?? 5} min',
                            style: const TextStyle(
                              color: Color(0xFF00E676),
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.5,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            '(${(_targetSpot?.distanceKm ?? 1.4).toStringAsFixed(1)} km)',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.7),
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),

                      // Speedometer Badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF00E5FF).withOpacity(0.12),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(0xFF00E5FF).withOpacity(0.3),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.speed_rounded,
                                color: Color(0xFF00E5FF), size: 14),
                            const SizedBox(width: 4),
                            Text(
                              '${_currentSpeedKmh.toStringAsFixed(0)} km/h',
                              style: const TextStyle(
                                color: Color(0xFF00E5FF),
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  // Destination Name & Address
                  Row(
                    children: [
                      const Icon(Icons.location_pin,
                          color: Color(0xFF00E5FF), size: 16),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          _targetSpot?.name ?? 'Phoenix Smart Parking',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14.5,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (_targetSpot?.twoWheelerCapacity != null ||
                          _targetSpot?.carCapacity != null)
                        Text(
                          '${_targetSpot?.twoWheelerCapacity ?? 0} Bikes • ${_targetSpot?.carCapacity ?? 0} Cars',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.55),
                            fontSize: 11,
                          ),
                        ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  // Primary CTA Button: Get Ticket / View Ticket
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF00E5FF),
                        foregroundColor: Colors.black,
                        elevation: 4,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      onPressed: () {
                        if (hasActiveTicket) {
                          context.push('/ticket');
                        } else if (_targetSpot != null) {
                          ref.read(selectedParkingSpotProvider.notifier).state =
                              _targetSpot;
                          context.push('/book-now');
                        }
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            hasActiveTicket
                                ? Icons.qr_code_scanner_rounded
                                : Icons.confirmation_num_rounded,
                            color: Colors.black,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            hasActiveTicket
                                ? 'View Entry Ticket'
                                : 'Get Parking Ticket',
                            style: const TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
