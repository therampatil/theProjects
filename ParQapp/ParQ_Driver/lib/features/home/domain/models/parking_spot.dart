/// Represents a single pricing tier (e.g. Two-wheeler per hour, Car per day)
class ParkingPriceTier {
  final String id;
  final String vehicle;
  final double amount;
  final String period;
  final int sortOrder;

  const ParkingPriceTier({
    required this.id,
    required this.vehicle,
    required this.amount,
    required this.period,
    this.sortOrder = 0,
  });

  factory ParkingPriceTier.fromJson(Map<String, dynamic> json) {
    return ParkingPriceTier(
      id: json['id']?.toString() ?? '',
      vehicle: json['vehicle']?.toString() ?? 'Vehicle',
      amount: double.tryParse(json['amount']?.toString() ?? '') ?? 0.0,
      period: json['period']?.toString() ?? 'Per hour',
      sortOrder: (json['sort_order'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'vehicle': vehicle,
        'amount': amount,
        'period': period,
        'sort_order': sortOrder,
      };

  String get formattedRate {
    final cleanPeriod = period.toLowerCase().replaceAll('per ', '').trim();
    return '₹${amount.toStringAsFixed(0)} / $cleanPeriod';
  }
}

/// Parking spot model aligned with the ParQ Admin Panel discovery MVP.
/// Does NOT include live availability, booking, or IoT device fields.
class ParkingSpot {
  final String id;
  final String name;
  final String? description;
  final String address;
  final String? locality;
  final double latitude;
  final double longitude;

  // Pricing
  final double? hourlyRate;
  final String? pricingInfo; // e.g. "₹50/hr for cars, ₹20/hr for bikes"
  final List<String> paymentModes; // e.g. ["UPI", "Cash", "FASTag"]
  final List<ParkingPriceTier> priceTiers; // Structured rates from authority_prices

  // Capacity — only shown when confirmed
  final int? totalSlots;
  final int? twoWheelerCapacity;
  final int? carCapacity;

  // Media
  final String? imageUrl;
  final List<String> imageGallery;
  final List<String> videoUrls;

  // Ratings
  final double rating;
  final int reviewsCount;

  // Category & Access
  final String? category; // "Basement", "Open Lot", "Multi-level", "Street"
  final String? accessType; // "Public", "Restricted", "Permit Only"
  final List<String> vehicleTypes; // ["Car", "Bike", "SUV", "EV", "Truck"]

  // Facilities
  final bool isCovered;
  final bool hasEvCharging;
  final bool hasSecurity;
  final List<String> facilities; // ["CCTV", "Wheelchair Access", "Restroom", "Valet"]

  // Operating hours
  final String? operatingHours; // e.g. "24/7" or "6:00 AM – 11:00 PM"

  // Rules & Restrictions
  final String? restrictions; // e.g. "No oversized vehicles"
  final String? parkingRules; // e.g. "Park within marked lines. No overnight parking."

  // Authority / Operator
  final String? authorityName;
  final String? authorityContact; // only when approved for public display
  final String? authorityType; // "Individual", "Society", "Commercial"

  // Status & Verification
  final bool isVerified;
  final String status; // "published", "draft", "archived"

  // Calculated / display
  final double distanceKm;
  final int estimatedMinutes;
  final bool isSaved;

  const ParkingSpot({
    required this.id,
    required this.name,
    this.description,
    required this.address,
    this.locality,
    required this.latitude,
    required this.longitude,
    this.hourlyRate,
    this.pricingInfo,
    this.paymentModes = const [],
    this.priceTiers = const [],
    this.totalSlots,
    this.twoWheelerCapacity,
    this.carCapacity,
    this.imageUrl,
    this.imageGallery = const [],
    this.videoUrls = const [],
    this.rating = 4.8,
    this.reviewsCount = 0,
    this.category,
    this.accessType,
    this.vehicleTypes = const ['Car'],
    this.isCovered = false,
    this.hasEvCharging = false,
    this.hasSecurity = false,
    this.facilities = const [],
    this.operatingHours,
    this.restrictions,
    this.parkingRules,
    this.authorityName,
    this.authorityContact,
    this.authorityType,
    this.isVerified = false,
    this.status = 'published',
    this.distanceKm = 1.2,
    this.estimatedMinutes = 5,
    this.isSaved = false,
  });

  /// Check whether this parking spot has dedicated two-wheeler bays or supports two-wheelers
  bool get hasTwoWheelerParking =>
      (twoWheelerCapacity != null && twoWheelerCapacity! > 0) ||
      vehicleTypes.any((v) {
        final l = v.toLowerCase();
        return l.contains('two') ||
            l.contains('bike') ||
            l.contains('scooter') ||
            l.contains('motorcycle');
      });

  /// Check whether this parking spot has dedicated car bays or supports four-wheelers
  bool get hasCarParking =>
      (carCapacity != null && carCapacity! > 0) ||
      vehicleTypes.any((v) {
        final l = v.toLowerCase();
        return l.contains('car') ||
            l.contains('four') ||
            l.contains('sedan') ||
            l.contains('suv');
      });

  /// Filtered price tiers for two-wheelers / bikes
  List<ParkingPriceTier> get twoWheelerPrices => priceTiers.where((p) {
        final l = p.vehicle.toLowerCase();
        return l.contains('two') ||
            l.contains('bike') ||
            l.contains('scooter') ||
            l.contains('motorcycle');
      }).toList();

  /// Filtered price tiers for cars / 4-wheelers
  List<ParkingPriceTier> get carPrices => priceTiers.where((p) {
        final l = p.vehicle.toLowerCase();
        return l.contains('car') ||
            l.contains('four') ||
            l.contains('sedan') ||
            l.contains('suv');
      }).toList();

  /// Formatted price string — returns multi-tier rates if available, or fallback rate
  String? get formattedPrice {
    if (twoWheelerPrices.isNotEmpty && carPrices.isNotEmpty) {
      final p2w = twoWheelerPrices.first;
      final pCar = carPrices.first;
      return '🛵 ₹${p2w.amount.toStringAsFixed(0)} • 🚗 ₹${pCar.amount.toStringAsFixed(0)} /hr';
    }
    if (twoWheelerPrices.isNotEmpty) {
      final p = twoWheelerPrices.first;
      return '🛵 ${p.formattedRate}';
    }
    if (hourlyRate != null && hourlyRate! > 0) {
      return '₹ ${hourlyRate!.toStringAsFixed(0)} /hr';
    }
    if (pricingInfo != null && pricingInfo!.isNotEmpty) {
      return pricingInfo;
    }
    return null;
  }

  /// Formatted price tailored to active car or bike filter
  String? formattedPriceFiltered({bool forCar = false, bool forBike = false}) {
    if (forBike && twoWheelerPrices.isNotEmpty) {
      final p = twoWheelerPrices.first;
      return '🛵 ${p.formattedRate}';
    }
    if (forCar && carPrices.isNotEmpty) {
      final p = carPrices.first;
      return '🚗 ${p.formattedRate}';
    }
    return formattedPrice;
  }

  String get formattedDistance =>
      '$estimatedMinutes min (${distanceKm.toStringAsFixed(1)} km)';

  factory ParkingSpot.fromJson(Map<String, dynamic> json) {
    // If the record comes from the Admin Panel's `authorities` table
    if (json.containsKey('p_name') ||
        json.containsKey('p_address') ||
        json.containsKey('lat')) {
      return ParkingSpot.fromAuthority(json);
    }

    final rawTiers = json['price_tiers'] as List?;
    final List<ParkingPriceTier> tiers = [];
    if (rawTiers != null) {
      for (final t in rawTiers) {
        if (t is Map<String, dynamic>) {
          tiers.add(ParkingPriceTier.fromJson(t));
        }
      }
    }

    return ParkingSpot(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? 'Parking Spot',
      description: json['description'] as String?,
      address: json['address'] as String? ?? '',
      locality: json['locality'] as String?,
      latitude: (json['latitude'] as num?)?.toDouble() ?? 18.5204,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 73.8567,
      hourlyRate: (json['hourly_rate'] as num?)?.toDouble(),
      pricingInfo: json['pricing_info'] as String?,
      paymentModes: (json['payment_modes'] as List?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      priceTiers: tiers,
      totalSlots: json['total_slots'] as int?,
      twoWheelerCapacity: json['two_wheeler_capacity'] as int?,
      carCapacity: json['car_capacity'] as int?,
      imageUrl: json['image_url'] as String?,
      imageGallery: (json['image_gallery'] as List?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      videoUrls: (json['video_urls'] as List?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      rating: (json['rating'] as num?)?.toDouble() ?? 4.8,
      reviewsCount: json['reviews_count'] as int? ?? 0,
      category: json['category'] as String?,
      accessType: json['access_type'] as String?,
      vehicleTypes: (json['vehicle_types'] as List?)
              ?.map((e) => e.toString())
              .toList() ??
          ['Car'],
      isCovered: json['is_covered'] as bool? ?? false,
      hasEvCharging: json['has_ev_charging'] as bool? ?? false,
      hasSecurity: json['has_security'] as bool? ?? false,
      facilities: (json['facilities'] as List?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      operatingHours: json['operating_hours'] as String?,
      restrictions: json['restrictions'] as String?,
      parkingRules: json['parking_rules'] as String?,
      authorityName: json['authority_name'] as String?,
      authorityContact: json['authority_contact'] as String?,
      authorityType: json['authority_type'] as String?,
      isVerified: json['is_verified'] as bool? ?? false,
      status: json['status'] as String? ?? 'published',
      distanceKm: (json['distance_km'] as num?)?.toDouble() ?? 1.5,
      estimatedMinutes: json['estimated_minutes'] as int? ?? 6,
      isSaved: json['is_saved'] as bool? ?? false,
    );
  }

  /// Maps a record directly from ParQ Admin Panel's `authorities` relational schema
  factory ParkingSpot.fromAuthority(Map<String, dynamic> json) {
    final String spotName = (json['p_name'] as String?)?.isNotEmpty == true
        ? json['p_name'] as String
        : (json['name'] as String? ?? 'ParQ Parking Facility');

    final String spotAddress = (json['p_address'] as String?)?.isNotEmpty == true
        ? json['p_address'] as String
        : (json['address'] as String? ?? 'Pune, Maharashtra');

    final String? locality = (json['p_locality'] as String?)?.isNotEmpty == true
        ? json['p_locality'] as String
        : (json['locality'] as String?);

    final double lat = double.tryParse(json['lat']?.toString() ?? '') ?? 18.5204;
    final double lng = double.tryParse(json['lng']?.toString() ?? '') ?? 73.8567;

    // Parse facilities list
    final List<String> facilitiesList = (json['facilities'] as List?)
            ?.map((e) => e.toString())
            .toList() ??
        [];

    final bool isCovered = facilitiesList.any(
        (f) => f.toLowerCase().contains('covered') || f.toLowerCase().contains('basement'));
    final bool hasEv = facilitiesList.any((f) => f.toLowerCase().contains('ev'));
    final bool hasSec = facilitiesList.any(
        (f) => f.toLowerCase().contains('cctv') || f.toLowerCase().contains('security'));

    // Capacity (supports cap2w, cap_car, and cap_total from authorities)
    final int? cap2w = int.tryParse(json['cap2w']?.toString() ?? '') ??
        int.tryParse(json['cap_2w']?.toString() ?? '');
    final int? capCar = int.tryParse(json['cap_car']?.toString() ?? '');
    final int? totalSlots = int.tryParse(json['cap_total']?.toString() ?? '') ??
        ((cap2w != null || capCar != null) ? ((cap2w ?? 0) + (capCar ?? 0)) : null);

    // Parse all price tiers from authority_prices join
    final List<ParkingPriceTier> priceTiers = [];
    final rawPrices = json['authority_prices'] as List?;
    if (rawPrices != null) {
      for (final p in rawPrices) {
        if (p is Map<String, dynamic>) {
          priceTiers.add(ParkingPriceTier.fromJson(p));
        }
      }
      priceTiers.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    }

    // Pricing summary
    double? hourlyRate;
    String? pricingInfo;
    if (priceTiers.isNotEmpty) {
      final firstHourly = priceTiers.firstWhere(
        (t) => t.period.toLowerCase().contains('hour'),
        orElse: () => priceTiers.first,
      );
      hourlyRate = firstHourly.amount;

      // Build descriptive summary e.g. "Two-wheelers: ₹5/hr • Cars: ₹20/hr"
      final parts = <String>[];
      for (final tier in priceTiers) {
        parts.add('${tier.vehicle}: ${tier.formattedRate}');
      }
      pricingInfo = parts.join(' • ');
    }

    // Media & Photos
    String? coverImage;
    final List<String> gallery = [];
    final media = json['authority_media'] as List?;
    if (media != null && media.isNotEmpty) {
      for (final m in media) {
        final item = m as Map<String, dynamic>;
        final src = item['src']?.toString();
        if (src != null && src.isNotEmpty) {
          gallery.add(src);
        }
      }
      if (gallery.isNotEmpty) {
        coverImage = gallery.first;
      }
    }

    // Operating hours
    String? operatingHours;
    if (json['open24'] == true) {
      operatingHours = 'Open 24 Hours';
    } else if (json['open'] != null && json['close'] != null) {
      operatingHours = '${json['open']} - ${json['close']}';
    }

    // Contact (only display if approved)
    final bool showContact = json['show_contact_publicly'] == true;
    final String? authorityContact = showContact ? json['phone'] as String? : null;

    final String? rules = (json['rules'] as String?)?.isNotEmpty == true
        ? json['rules'] as String
        : (json['directions'] as String?);

    return ParkingSpot(
      id: json['id'] as String? ?? '',
      name: spotName,
      description: (json['p_description'] as String?)?.isNotEmpty == true
          ? json['p_description'] as String
          : json['description'] as String?,
      address: spotAddress,
      locality: locality,
      latitude: lat,
      longitude: lng,
      hourlyRate: hourlyRate,
      pricingInfo: pricingInfo,
      paymentModes: (json['payments'] as List?)
              ?.map((e) => e.toString())
              .toList() ??
          ['UPI', 'FASTag', 'Cash'],
      priceTiers: priceTiers,
      totalSlots: totalSlots,
      twoWheelerCapacity: cap2w,
      carCapacity: capCar,
      imageUrl: coverImage ?? 'assets/Parking_1.jpeg',
      imageGallery: gallery,
      rating: 4.8,
      reviewsCount: 14,
      category: json['p_category'] as String? ?? json['category'] as String?,
      accessType: json['access'] as String? ?? 'Public parking',
      vehicleTypes: (json['vehicles'] as List?)
              ?.map((e) => e.toString())
              .toList() ??
          ['Car', 'Two-wheeler'],
      isCovered: isCovered,
      hasEvCharging: hasEv,
      hasSecurity: hasSec,
      facilities: facilitiesList,
      operatingHours: operatingHours,
      restrictions: json['entry_restrictions'] as String?,
      parkingRules: rules,
      authorityName: json['name'] as String?,
      authorityContact: authorityContact,
      authorityType: json['category'] as String?,
      isVerified: json['listing_verified'] == true ||
          json['verification'] == 'Verified',
      status: (json['status'] as String? ?? 'Published').toLowerCase(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'address': address,
      'locality': locality,
      'latitude': latitude,
      'longitude': longitude,
      'hourly_rate': hourlyRate,
      'pricing_info': pricingInfo,
      'payment_modes': paymentModes,
      'price_tiers': priceTiers.map((t) => t.toJson()).toList(),
      'total_slots': totalSlots,
      'two_wheeler_capacity': twoWheelerCapacity,
      'car_capacity': carCapacity,
      'image_url': imageUrl,
      'image_gallery': imageGallery,
      'video_urls': videoUrls,
      'rating': rating,
      'reviews_count': reviewsCount,
      'category': category,
      'access_type': accessType,
      'vehicle_types': vehicleTypes,
      'is_covered': isCovered,
      'has_ev_charging': hasEvCharging,
      'has_security': hasSecurity,
      'facilities': facilities,
      'operating_hours': operatingHours,
      'restrictions': restrictions,
      'parking_rules': parkingRules,
      'authority_name': authorityName,
      'authority_contact': authorityContact,
      'authority_type': authorityType,
      'is_verified': isVerified,
      'status': status,
    };
  }

  ParkingSpot copyWith({
    String? id,
    String? name,
    String? description,
    String? address,
    String? locality,
    double? latitude,
    double? longitude,
    double? hourlyRate,
    String? pricingInfo,
    List<String>? paymentModes,
    List<ParkingPriceTier>? priceTiers,
    int? totalSlots,
    int? twoWheelerCapacity,
    int? carCapacity,
    String? imageUrl,
    List<String>? imageGallery,
    List<String>? videoUrls,
    double? rating,
    int? reviewsCount,
    String? category,
    String? accessType,
    List<String>? vehicleTypes,
    bool? isCovered,
    bool? hasEvCharging,
    bool? hasSecurity,
    List<String>? facilities,
    String? operatingHours,
    String? restrictions,
    String? parkingRules,
    String? authorityName,
    String? authorityContact,
    String? authorityType,
    bool? isVerified,
    String? status,
    double? distanceKm,
    int? estimatedMinutes,
    bool? isSaved,
  }) {
    return ParkingSpot(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      address: address ?? this.address,
      locality: locality ?? this.locality,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      hourlyRate: hourlyRate ?? this.hourlyRate,
      pricingInfo: pricingInfo ?? this.pricingInfo,
      paymentModes: paymentModes ?? this.paymentModes,
      priceTiers: priceTiers ?? this.priceTiers,
      totalSlots: totalSlots ?? this.totalSlots,
      twoWheelerCapacity: twoWheelerCapacity ?? this.twoWheelerCapacity,
      carCapacity: carCapacity ?? this.carCapacity,
      imageUrl: imageUrl ?? this.imageUrl,
      imageGallery: imageGallery ?? this.imageGallery,
      videoUrls: videoUrls ?? this.videoUrls,
      rating: rating ?? this.rating,
      reviewsCount: reviewsCount ?? this.reviewsCount,
      category: category ?? this.category,
      accessType: accessType ?? this.accessType,
      vehicleTypes: vehicleTypes ?? this.vehicleTypes,
      isCovered: isCovered ?? this.isCovered,
      hasEvCharging: hasEvCharging ?? this.hasEvCharging,
      hasSecurity: hasSecurity ?? this.hasSecurity,
      facilities: facilities ?? this.facilities,
      operatingHours: operatingHours ?? this.operatingHours,
      restrictions: restrictions ?? this.restrictions,
      parkingRules: parkingRules ?? this.parkingRules,
      authorityName: authorityName ?? this.authorityName,
      authorityContact: authorityContact ?? this.authorityContact,
      authorityType: authorityType ?? this.authorityType,
      isVerified: isVerified ?? this.isVerified,
      status: status ?? this.status,
      distanceKm: distanceKm ?? this.distanceKm,
      estimatedMinutes: estimatedMinutes ?? this.estimatedMinutes,
      isSaved: isSaved ?? this.isSaved,
    );
  }
}
