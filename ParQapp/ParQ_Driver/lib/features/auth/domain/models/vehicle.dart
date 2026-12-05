class Vehicle {
  final String id;
  final String userId;
  final String vehicleType;
  final String licensePlate;
  final String brand;
  final String model;
  final String? color;
  final String? vehiclePhotoUrl;
  final bool isVerified;
  final bool isDefault;
  final DateTime? createdAt;

  const Vehicle({
    required this.id,
    required this.userId,
    this.vehicleType = 'Car',
    required this.licensePlate,
    required this.brand,
    required this.model,
    this.color,
    this.vehiclePhotoUrl,
    this.isVerified = false,
    this.isDefault = true,
    this.createdAt,
  });

  String get makeModel => '$brand $model'.trim();

  factory Vehicle.fromJson(Map<String, dynamic> json) {
    return Vehicle(
      id: json['id'] as String? ?? '',
      userId: json['user_id'] as String? ?? '',
      vehicleType: json['vehicle_type'] as String? ?? 'Car',
      licensePlate: json['license_plate'] as String? ?? '',
      brand: json['brand'] as String? ?? '',
      model: json['model'] as String? ?? '',
      color: json['color'] as String?,
      vehiclePhotoUrl: json['vehicle_photo_url'] as String?,
      isVerified: json['is_verified'] as bool? ?? false,
      isDefault: json['is_default'] as bool? ?? true,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'vehicle_type': vehicleType,
      'license_plate': licensePlate,
      'brand': brand,
      'model': model,
      'color': color,
      'vehicle_photo_url': vehiclePhotoUrl,
      'is_verified': isVerified,
      'is_default': isDefault,
      'created_at': createdAt?.toIso8601String(),
    };
  }

  Vehicle copyWith({
    String? id,
    String? userId,
    String? vehicleType,
    String? licensePlate,
    String? brand,
    String? model,
    String? color,
    String? vehiclePhotoUrl,
    bool? isVerified,
    bool? isDefault,
    DateTime? createdAt,
  }) {
    return Vehicle(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      vehicleType: vehicleType ?? this.vehicleType,
      licensePlate: licensePlate ?? this.licensePlate,
      brand: brand ?? this.brand,
      model: model ?? this.model,
      color: color ?? this.color,
      vehiclePhotoUrl: vehiclePhotoUrl ?? this.vehiclePhotoUrl,
      isVerified: isVerified ?? this.isVerified,
      isDefault: isDefault ?? this.isDefault,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
