import 'package:flutter/material.dart';

class Booking {
  final String id;
  final String userId;
  final String parkingSpotId;
  final String parkingSpotName;
  final String parkingSpotAddress;
  final String? vehicleId;
  final String? vehicleLicensePlate;
  final String bookingCode;
  final DateTime startTime;
  final DateTime endTime;
  final double durationHours;
  final double totalAmount;
  final String status; // 'active', 'completed', 'cancelled'
  final String paymentMethod;
  final String qrCodeData;
  final DateTime createdAt;

  const Booking({
    required this.id,
    required this.userId,
    required this.parkingSpotId,
    required this.parkingSpotName,
    required this.parkingSpotAddress,
    this.vehicleId,
    this.vehicleLicensePlate,
    required this.bookingCode,
    required this.startTime,
    required this.endTime,
    required this.durationHours,
    required this.totalAmount,
    this.status = 'active',
    this.paymentMethod = 'UPI',
    required this.qrCodeData,
    required this.createdAt,
  });

  bool get isActive => status == 'active';
  bool get isCompleted => status == 'completed';
  bool get isCancelled => status == 'cancelled';

  factory Booking.fromJson(Map<String, dynamic> json) {
    return Booking(
      id: json['id'] as String? ?? '',
      userId: json['user_id'] as String? ?? '',
      parkingSpotId: json['parking_spot_id'] as String? ?? '',
      parkingSpotName: json['parking_spot_name'] as String? ??
          (json['parking_spots'] != null
              ? json['parking_spots']['name'] as String? ?? 'Parking Spot'
              : 'Parking Spot'),
      parkingSpotAddress: json['parking_spot_address'] as String? ??
          (json['parking_spots'] != null
              ? json['parking_spots']['address'] as String? ?? 'Pune'
              : 'Pune'),
      vehicleId: json['vehicle_id'] as String?,
      vehicleLicensePlate: json['vehicle_license_plate'] as String?,
      bookingCode: json['booking_code'] as String? ?? '',
      startTime: DateTime.tryParse(json['start_time'] as String? ?? '') ??
          DateTime.now(),
      endTime: DateTime.tryParse(json['end_time'] as String? ?? '') ??
          DateTime.now().add(const Duration(hours: 1)),
      durationHours: (json['duration_hours'] as num?)?.toDouble() ?? 1.0,
      totalAmount: (json['total_amount'] as num?)?.toDouble() ?? 59.0,
      status: json['status'] as String? ?? 'active',
      paymentMethod: json['payment_method'] as String? ?? 'UPI',
      qrCodeData: json['qr_code_data'] as String? ?? '',
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'parking_spot_id': parkingSpotId,
      'vehicle_id': vehicleId,
      'booking_code': bookingCode,
      'start_time': startTime.toIso8601String(),
      'end_time': endTime.toIso8601String(),
      'duration_hours': durationHours,
      'total_amount': totalAmount,
      'status': status,
      'payment_method': paymentMethod,
      'qr_code_data': qrCodeData,
      'created_at': createdAt.toIso8601String(),
    };
  }

  Booking copyWith({
    String? id,
    String? userId,
    String? parkingSpotId,
    String? parkingSpotName,
    String? parkingSpotAddress,
    String? vehicleId,
    String? vehicleLicensePlate,
    String? bookingCode,
    DateTime? startTime,
    DateTime? endTime,
    double? durationHours,
    double? totalAmount,
    String? status,
    String? paymentMethod,
    String? qrCodeData,
    DateTime? createdAt,
  }) {
    return Booking(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      parkingSpotId: parkingSpotId ?? this.parkingSpotId,
      parkingSpotName: parkingSpotName ?? this.parkingSpotName,
      parkingSpotAddress: parkingSpotAddress ?? this.parkingSpotAddress,
      vehicleId: vehicleId ?? this.vehicleId,
      vehicleLicensePlate: vehicleLicensePlate ?? this.vehicleLicensePlate,
      bookingCode: bookingCode ?? this.bookingCode,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      durationHours: durationHours ?? this.durationHours,
      totalAmount: totalAmount ?? this.totalAmount,
      status: status ?? this.status,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      qrCodeData: qrCodeData ?? this.qrCodeData,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class BookingDraft {
  final String spotId;
  final String spotName;
  final String spotAddress;
  final double hourlyRate;
  final DateTime selectedDate;
  final TimeOfDay arrivalTime;
  final double durationHours;
  final String? vehicleId;
  final String? vehiclePlate;

  const BookingDraft({
    required this.spotId,
    required this.spotName,
    required this.spotAddress,
    required this.hourlyRate,
    required this.selectedDate,
    required this.arrivalTime,
    required this.durationHours,
    this.vehicleId,
    this.vehiclePlate,
  });

  double get subtotal => hourlyRate * durationHours;
  double get serviceTax => subtotal * 0.18;
  double get totalAmount => subtotal + serviceTax;

  DateTime get startDateTime {
    return DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
      arrivalTime.hour,
      arrivalTime.minute,
    );
  }

  DateTime get endDateTime {
    final start = startDateTime;
    final totalMinutes = (durationHours * 60).round();
    return start.add(Duration(minutes: totalMinutes));
  }
}
