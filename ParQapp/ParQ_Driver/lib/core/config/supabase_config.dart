import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Centralized configuration managing two distinct database connections:
/// 1. [driverClient] -> Driver details & App database:
///    Contains user auth, profiles, driver vehicles, bookings, notifications, feedback.
/// 2. [parkingClient] -> Parking details database:
///    Contains authorities, parking spots, pricing tiers, media galleries, facility live slots.
///
/// Provide values via `--dart-define` or `--dart-define-from-file=.env.json`.
class SupabaseConfig {
  // ===========================================================================
  // 1. DRIVER DETAILS & APP DATABASE (ParQ_App_Driver)
  // ===========================================================================
  static const String driverUrl = String.fromEnvironment(
    'DRIVER_SUPABASE_URL',
  );

  static const String driverAnonKey = String.fromEnvironment(
    'DRIVER_SUPABASE_ANON_KEY',
  );

  // ===========================================================================
  // 2. PARKING DETAILS DATABASE (ParQ Parking Admin Panel)
  // ===========================================================================
  static const String parkingUrl = String.fromEnvironment(
    'PARKING_SUPABASE_URL',
  );

  static const String parkingAnonKey = String.fromEnvironment(
    'PARKING_SUPABASE_ANON_KEY',
  );

  static bool _isDriverInitialized = false;
  static bool _isParkingInitialized = false;

  static SupabaseClient? _parkingClientInstance;

  static bool get isInitialized => _isDriverInitialized;
  static bool get isParkingInitialized => _isParkingInitialized;

  /// Primary client for Driver App (Auth, Profiles, Vehicles, Bookings, Notifications)
  static SupabaseClient? get driverClient {
    if (_isDriverInitialized) {
      return Supabase.instance.client;
    }
    return null;
  }

  /// Backward-compatible alias for driver app features
  static SupabaseClient? get client => driverClient;

  /// Dedicated client strictly for Parking Details & Discovery (authorities, prices, media)
  static SupabaseClient? get parkingClient => _parkingClientInstance;

  /// Initialize both database connections safely
  static Future<void> initialize() async {
    // 1. Initialize Driver & App Database (Supabase Flutter singleton handles auth persistence)
    if (driverUrl.isNotEmpty && driverAnonKey.isNotEmpty) {
      try {
        await Supabase.initialize(
          url: driverUrl,
          anonKey: driverAnonKey,
          debug: kDebugMode,
        );
        _isDriverInitialized = true;
        debugPrint('✅ [Driver DB] Connected successfully to $driverUrl');
      } catch (e) {
        debugPrint('❌ [Driver DB] Initialization error: $e');
      }
    } else {
      debugPrint(
        '⚠️ [Driver DB] DRIVER_SUPABASE_URL or DRIVER_SUPABASE_ANON_KEY not set.',
      );
    }

    // 2. Initialize Parking Details Database (standalone client for parking data)
    if (parkingUrl.isNotEmpty && parkingAnonKey.isNotEmpty) {
      try {
        _parkingClientInstance = SupabaseClient(
          parkingUrl,
          parkingAnonKey,
        );
        _isParkingInitialized = true;
        debugPrint('✅ [Parking DB] Connected successfully to $parkingUrl');
      } catch (e) {
        debugPrint('❌ [Parking DB] Initialization error: $e');
      }
    } else {
      debugPrint(
        '⚠️ [Parking DB] PARKING_SUPABASE_URL or PARKING_SUPABASE_ANON_KEY not set.',
      );
    }
  }
}

