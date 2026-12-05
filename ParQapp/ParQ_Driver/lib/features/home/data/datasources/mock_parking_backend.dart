import '../../../../core/services/location_service.dart';
import '../../domain/models/parking_spot.dart';
import 'parking_data_source.dart';

/// In-memory mock backend for Parking Discovery MVP.
/// Simulates a REST / PostgreSQL database with realistic geolocation querying,
/// distance calculations, and bookmarking. No booking or slot mutation.
class MockParkingBackendDataSource implements ParkingDataSource {
  final Set<String> _savedSpotIds = {};

  final List<ParkingSpot> _database = [
    const ParkingSpot(
      id: 'spot-1',
      name: 'Rohan Anand Parking',
      description:
          'A premium covered parking facility near Somatane Phata with 24/7 security surveillance, EV charging stations, and well-marked bays. Ideal for daily commuters and weekend shoppers.',
      address: 'Somatane Phata, Pune',
      locality: 'Somatane Phata',
      latitude: 18.5626,
      longitude: 73.9168,
      hourlyRate: 50.0,
      pricingInfo: '₹50/hr for Cars • ₹20/hr for Bikes',
      paymentModes: ['UPI', 'Cash', 'FASTag'],
      totalSlots: 60,
      imageUrl: 'assets/Parking_1.jpeg',
      imageGallery: [
        'assets/Parking_1.jpeg',
        'assets/Parking_2.jpeg',
        'assets/Parking_3.jpeg'
      ],
      rating: 4.9,
      reviewsCount: 340,
      category: 'Basement',
      accessType: 'Public',
      vehicleTypes: ['Car', 'Bike', 'SUV'],
      isCovered: true,
      hasEvCharging: true,
      hasSecurity: true,
      facilities: ['CCTV', 'EV Charging', 'Wheelchair Access', 'Restroom'],
      operatingHours: '24/7',
      restrictions: 'No oversized vehicles above 7 feet height',
      parkingRules:
          'Park within marked lines. Engine must be turned off. No overnight camping.',
      authorityName: 'Rohan Developers Pvt. Ltd.',
      authorityContact: '+91 98765 43210',
      authorityType: 'Commercial',
      isVerified: true,
      status: 'published',
    ),
    const ParkingSpot(
      id: 'spot-2',
      name: 'Laxmi Parking Space',
      description:
          'Covered parking facility on Talegaon Road with CCTV monitoring and convenient access from the main highway. Suitable for both short and long-duration parking.',
      address: 'Somatane Phata, Talegaon Road, Pune',
      locality: 'Talegaon Road',
      latitude: 18.5670,
      longitude: 73.9210,
      hourlyRate: 40.0,
      pricingInfo: '₹40/hr for Cars • ₹15/hr for Bikes',
      paymentModes: ['UPI', 'Cash'],
      totalSlots: 45,
      imageUrl: 'assets/Parking_2.jpeg',
      imageGallery: ['assets/Parking_2.jpeg', 'assets/Parking_1.jpeg'],
      rating: 4.8,
      reviewsCount: 180,
      category: 'Multi-level',
      accessType: 'Public',
      vehicleTypes: ['Car', 'Bike'],
      isCovered: true,
      hasEvCharging: false,
      hasSecurity: true,
      facilities: ['CCTV', 'Valet Available'],
      operatingHours: '6:00 AM – 11:00 PM',
      parkingRules: 'Keep valuables with you. Management not responsible for theft.',
      authorityName: 'Laxmi Enterprises',
      authorityType: 'Society',
      isVerified: true,
      status: 'published',
    ),
    const ParkingSpot(
      id: 'spot-3',
      name: 'Dehu Road Express Bay',
      description:
          'Open-air parking lot conveniently located on the Old Mumbai-Pune Highway. Spacious bays with easy entry/exit for larger vehicles including SUVs.',
      address: 'Old Mumbai-Pune Hwy, Dehu Road',
      locality: 'Dehu Road',
      latitude: 18.7180,
      longitude: 73.7270,
      hourlyRate: 35.0,
      paymentModes: ['Cash'],
      totalSlots: 50,
      imageUrl: 'assets/Parking_3.jpeg',
      imageGallery: ['assets/Parking_3.jpeg'],
      rating: 4.5,
      reviewsCount: 110,
      category: 'Open Lot',
      accessType: 'Public',
      vehicleTypes: ['Car', 'Bike', 'SUV', 'Truck'],
      isCovered: false,
      hasEvCharging: false,
      hasSecurity: true,
      facilities: ['CCTV', 'Night Lighting'],
      operatingHours: '5:00 AM – 12:00 AM',
      restrictions: 'Trucks must use rear entrance only',
      parkingRules: 'Speed limit 10 km/h inside premises. No honking.',
      authorityName: 'Dehu Road Municipal Parking',
      authorityType: 'Commercial',
      isVerified: true,
      status: 'published',
    ),
    const ParkingSpot(
      id: 'spot-4',
      name: 'Sai Tech Park Bay',
      description:
          'Modern multi-level parking facility inside the Hinjewadi IT Park campus with dedicated EV charging bays, automated entry, and a premium valet service.',
      address: 'Hinjewadi Phase 1, Pune',
      locality: 'Hinjewadi',
      latitude: 18.5913,
      longitude: 73.7389,
      hourlyRate: 60.0,
      pricingInfo: '₹60/hr for Cars • ₹25/hr for Bikes • Monthly passes available',
      paymentModes: ['UPI', 'Card', 'FASTag'],
      totalSlots: 120,
      imageUrl: 'assets/Parking_3.jpeg',
      imageGallery: [
        'assets/Parking_3.jpeg',
        'assets/Parking_1.jpeg',
        'assets/Parking_2.jpeg'
      ],
      rating: 4.7,
      reviewsCount: 420,
      category: 'Multi-level',
      accessType: 'Restricted',
      vehicleTypes: ['Car', 'Bike', 'SUV', 'EV'],
      isCovered: true,
      hasEvCharging: true,
      hasSecurity: true,
      facilities: [
        'CCTV',
        'EV Charging',
        'Valet Available',
        'Restroom',
        'Car Wash'
      ],
      operatingHours: '24/7',
      restrictions: 'IT Park access card required for entry during office hours',
      parkingRules:
          'Park within marked bays only. EV bays reserved for electric vehicles.',
      authorityName: 'Sai Tech Park Management',
      authorityType: 'Commercial',
      isVerified: true,
      status: 'published',
    ),
    const ParkingSpot(
      id: 'spot-5',
      name: 'Wakad Metro Transit Parking',
      description:
          'Spacious parking near the upcoming Wakad Metro station. Great for park-and-ride commuters. Covered bays with EV charging infrastructure and a dedicated bike zone.',
      address: 'Dange Chowk, Wakad, Pune',
      locality: 'Wakad',
      latitude: 18.6012,
      longitude: 73.7635,
      hourlyRate: 45.0,
      paymentModes: ['UPI', 'Cash', 'Card'],
      totalSlots: 75,
      imageUrl: 'assets/Parking_1.jpeg',
      imageGallery: ['assets/Parking_1.jpeg', 'assets/Parking_2.jpeg'],
      rating: 4.8,
      reviewsCount: 260,
      category: 'Multi-level',
      accessType: 'Public',
      vehicleTypes: ['Car', 'Bike', 'SUV', 'EV'],
      isCovered: true,
      hasEvCharging: true,
      hasSecurity: true,
      facilities: ['CCTV', 'EV Charging', 'Wheelchair Access', 'Night Lighting'],
      operatingHours: '5:30 AM – 11:30 PM',
      parkingRules: 'No overnight parking unless monthly pass holder.',
      authorityName: 'Pune Metro Rail Corp.',
      authorityType: 'Commercial',
      isVerified: true,
      status: 'published',
    ),
    const ParkingSpot(
      id: 'spot-6',
      name: 'City Center Ground Lot',
      description:
          'Open-air ground lot in the heart of Shivaji Nagar. Walking distance to major commercial areas, courts, and bus stations. Basic facilities with 24-hour security guard.',
      address: 'Shivaji Nagar, Pune',
      locality: 'Shivaji Nagar',
      latitude: 18.5314,
      longitude: 73.8446,
      hourlyRate: 35.0,
      paymentModes: ['Cash', 'UPI'],
      totalSlots: 80,
      imageUrl: 'assets/Parking_2.jpeg',
      imageGallery: ['assets/Parking_2.jpeg'],
      rating: 4.6,
      reviewsCount: 95,
      category: 'Open Lot',
      accessType: 'Public',
      vehicleTypes: ['Car', 'Bike'],
      isCovered: false,
      hasEvCharging: false,
      hasSecurity: true,
      facilities: ['Night Lighting', 'Security Guard'],
      operatingHours: '24/7',
      restrictions: 'No commercial vehicles',
      parkingRules: 'Display parking receipt on dashboard at all times.',
      authorityName: 'PMC Parking Division',
      authorityType: 'Commercial',
      isVerified: false,
      status: 'published',
    ),
    const ParkingSpot(
      id: 'spot-7',
      name: 'Balewadi High Street Underground',
      description:
          'Premium underground parking at Balewadi High Street. Modern infrastructure with car wash services, valet assistance, and direct elevator access to the shopping complex.',
      address: 'Baner - Balewadi, Pune',
      locality: 'Balewadi',
      latitude: 18.5744,
      longitude: 73.7744,
      hourlyRate: 55.0,
      pricingInfo: '₹55/hr for Cars • First 30 mins free with shopping receipt',
      paymentModes: ['UPI', 'Card', 'Cash'],
      totalSlots: 70,
      imageUrl: 'assets/Parking_3.jpeg',
      imageGallery: [
        'assets/Parking_3.jpeg',
        'assets/Parking_1.jpeg',
        'assets/Parking_2.jpeg'
      ],
      rating: 4.8,
      reviewsCount: 230,
      category: 'Basement',
      accessType: 'Public',
      vehicleTypes: ['Car', 'Bike', 'SUV', 'EV'],
      isCovered: true,
      hasEvCharging: true,
      hasSecurity: true,
      facilities: [
        'CCTV',
        'EV Charging',
        'Valet Available',
        'Car Wash',
        'Restroom',
        'Wheelchair Access',
        'Elevator Access'
      ],
      operatingHours: '8:00 AM – 12:00 AM',
      parkingRules:
          'Speed limit 5 km/h. Follow directional arrows. Do not block fire exits.',
      authorityName: 'Balewadi High Street Management',
      authorityType: 'Commercial',
      isVerified: true,
      status: 'published',
    ),
  ];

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
    // Emulate backend network latency
    await Future.delayed(const Duration(milliseconds: 250));

    // Only show published spots
    final publishedSpots =
        _database.where((s) => s.status == 'published').toList();

    // 1. Calculate live geodesic distance & estimated minutes for each spot
    final spotsWithCalculatedDistance = publishedSpots.map((spot) {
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

    // 2. Sort by distance in ascending order (nearest spots first)
    spotsWithCalculatedDistance
        .sort((a, b) => a.distanceKm.compareTo(b.distanceKm));

    // 3. Apply filters
    var filtered = spotsWithCalculatedDistance;

    final hasSearch = searchQuery != null && searchQuery.trim().isNotEmpty;
    if (hasSearch) {
      final q = searchQuery.trim().toLowerCase();
      filtered = filtered.where((s) {
        return s.name.toLowerCase().contains(q) ||
            s.address.toLowerCase().contains(q) ||
            (s.locality?.toLowerCase().contains(q) ?? false) ||
            (s.description?.toLowerCase().contains(q) ?? false);
      }).toList();
    } else if (maxRadiusKm != null && maxRadiusKm > 0) {
      filtered = filtered.where((s) => s.distanceKm <= maxRadiusKm).toList();
    }

    if (coveredOnly == true) {
      filtered = filtered.where((s) => s.isCovered).toList();
    }

    if (evOnly == true) {
      filtered = filtered.where((s) => s.hasEvCharging).toList();
    }

    if (twoWheelerOnly == true) {
      filtered = filtered.where((s) => s.hasTwoWheelerParking).toList();
    }

    if (carOnly == true) {
      filtered = filtered.where((s) => s.hasCarParking).toList();
    }

    return filtered;
  }

  @override
  Future<ParkingSpot?> getSpotById(String spotId) async {
    await Future.delayed(const Duration(milliseconds: 100));
    try {
      final spot = _database.firstWhere((s) => s.id == spotId);
      return spot.copyWith(isSaved: _savedSpotIds.contains(spot.id));
    } catch (_) {
      return null;
    }
  }

  @override
  Future<bool> toggleSavedSpot(String spotId) async {
    await Future.delayed(const Duration(milliseconds: 100));
    if (_savedSpotIds.contains(spotId)) {
      _savedSpotIds.remove(spotId);
      return false;
    } else {
      _savedSpotIds.add(spotId);
      return true;
    }
  }

  @override
  bool isSpotSaved(String spotId) => _savedSpotIds.contains(spotId);

  @override
  Stream<void>? watchParkingUpdates() => null;
}
