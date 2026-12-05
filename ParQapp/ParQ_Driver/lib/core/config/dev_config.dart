import '../../features/auth/domain/models/app_user.dart';
import '../../features/auth/domain/models/vehicle.dart';

/// Configuration for Developer & Testing modes.
/// 
/// Set [bypassLoginForTesting] to true to skip entering login credentials
/// during development and start directly on the Home Screen.
/// 
/// Set to false when ready to test real Supabase authentication.
class DevConfig {
  /// When true:
  /// - App opens directly on the Home screen (skipping welcome/login).
  /// - Auth state is pre-populated with [testUser] and [testVehicle].
  /// Set to false to test real login and signup flow.
  static const bool bypassLoginForTesting = false;

  /// Default mock test driver user profile
  static const AppUser testUser = AppUser(
    id: 'test-driver-id-001',
    email: 'testdriver@parq.com',
    fullName: 'Test Driver',
    phoneNumber: '+91 98765 43210',
    role: 'driver',
  );

  /// Default mock vehicle associated with the driver
  static const Vehicle testVehicle = Vehicle(
    id: 'veh-test-001',
    userId: 'test-driver-id-001',
    licensePlate: 'MH 12 AB 1234',
    brand: 'Tesla',
    model: 'Model 3',
    vehicleType: 'Car',
  );
}
