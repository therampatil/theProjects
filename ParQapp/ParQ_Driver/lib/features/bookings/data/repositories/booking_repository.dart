import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/config/supabase_config.dart';
import '../../domain/models/booking.dart';

final bookingRepositoryProvider = Provider<BookingRepository>((ref) {
  return BookingRepository();
});

class BookingRepository {
  final List<Booking> _localBookings = [
    Booking(
      id: 'book-init-1',
      userId: 'driver-1',
      parkingSpotId: 'spot-1',
      parkingSpotName: 'Rohan Anand Parking',
      parkingSpotAddress: 'Somatane Phata, Pune',
      vehicleLicensePlate: 'MH 12 AB 1234',
      bookingCode: 'PARQ-2026-R891',
      startTime: DateTime.now().subtract(const Duration(minutes: 15)),
      endTime: DateTime.now().add(const Duration(minutes: 45)),
      durationHours: 1.0,
      totalAmount: 59.00,
      status: 'active',
      paymentMethod: 'UPI (GPay)',
      qrCodeData: '{"code":"PARQ-2026-R891","spot":"Rohan Anand Parking","valid":true}',
      createdAt: DateTime.now().subtract(const Duration(minutes: 20)),
    ),
  ];

  /// Create a new confirmed booking in Supabase or local store
  Future<Booking> createBooking({
    required BookingDraft draft,
    required String paymentMethod,
    required String userId,
  }) async {
    final client = SupabaseConfig.client;

    final randomSuffix = (Random().nextInt(9000) + 1000).toString();
    final bookingCode = 'PARQ-${DateTime.now().year}-$randomSuffix';
    final bookingId = 'book-${DateTime.now().millisecondsSinceEpoch}';

    final qrData = jsonEncode({
      'booking_code': bookingCode,
      'spot_id': draft.spotId,
      'spot_name': draft.spotName,
      'user_id': userId,
      'end_time': draft.endDateTime.toIso8601String(),
    });

    final newBooking = Booking(
      id: bookingId,
      userId: userId,
      parkingSpotId: draft.spotId,
      parkingSpotName: draft.spotName,
      parkingSpotAddress: draft.spotAddress,
      vehicleId: draft.vehicleId,
      vehicleLicensePlate: draft.vehiclePlate ?? 'MH 12 AB 1234',
      bookingCode: bookingCode,
      startTime: draft.startDateTime,
      endTime: draft.endDateTime,
      durationHours: draft.durationHours,
      totalAmount: draft.totalAmount,
      status: 'active',
      paymentMethod: paymentMethod,
      qrCodeData: qrData,
      createdAt: DateTime.now(),
    );

    if (client != null && userId != 'guest-driver-id') {
      try {
        await client.from('bookings').insert({
          'id': bookingId,
          'user_id': userId,
          'parking_spot_id': draft.spotId,
          'parking_spot_name': draft.spotName,
          'parking_spot_address': draft.spotAddress,
          'vehicle_id': draft.vehicleId,
          'vehicle_license_plate': draft.vehiclePlate ?? 'MH 12 AB 1234',
          'booking_code': bookingCode,
          'start_time': draft.startDateTime.toIso8601String(),
          'end_time': draft.endDateTime.toIso8601String(),
          'duration_hours': draft.durationHours,
          'total_amount': draft.totalAmount,
          'status': 'active',
          'payment_method': paymentMethod,
          'payment_status': 'completed',
          'qr_code_data': qrData,
        });
      } catch (e) {
        debugPrint('Supabase booking insert note: $e');
      }
    }

    _localBookings.insert(0, newBooking);
    return newBooking;
  }

  /// Fetch bookings for the current driver
  Future<List<Booking>> fetchUserBookings({
    required String userId,
    String? statusFilter,
  }) async {
    final client = SupabaseConfig.client;

    if (client != null && userId != 'guest-driver-id') {
      try {
        var query = client
            .from('bookings')
            .select('*, parking_spots(name, address)')
            .eq('user_id', userId);

        if (statusFilter != null && statusFilter != 'all') {
          query = query.eq('status', statusFilter);
        }

        final List<dynamic> records =
            await query.order('created_at', ascending: false);
        if (records.isNotEmpty) {
          return records.map((r) => Booking.fromJson(r as Map<String, dynamic>)).toList();
        }
      } catch (e) {
        debugPrint('Supabase bookings query note: $e (using local store)');
      }
    }

    await Future.delayed(const Duration(milliseconds: 300));
    if (statusFilter != null && statusFilter != 'all') {
      return _localBookings.where((b) => b.status == statusFilter).toList();
    }
    return List.unmodifiable(_localBookings);
  }

  /// Cancel an active booking
  Future<bool> cancelBooking(String bookingId) async {
    final client = SupabaseConfig.client;

    if (client != null) {
      try {
        await client
            .from('bookings')
            .update({'status': 'cancelled'})
            .eq('id', bookingId);
      } catch (e) {
        debugPrint('Supabase cancel booking note: $e');
      }
    }

    final index = _localBookings.indexWhere((b) => b.id == bookingId || b.bookingCode == bookingId);
    if (index != -1) {
      _localBookings[index] = _localBookings[index].copyWith(status: 'cancelled');
      return true;
    }
    return false;
  }
}
