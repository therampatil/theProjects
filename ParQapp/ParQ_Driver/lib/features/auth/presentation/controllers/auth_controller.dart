import 'dart:typed_data';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/auth_repository.dart';
import '../../domain/models/app_user.dart';
import '../../domain/models/vehicle.dart';

class AuthState {
  final bool isLoading;
  final AppUser? user;
  final String? errorMessage;
  final List<Vehicle> vehicles;

  const AuthState({
    this.isLoading = false,
    this.user,
    this.errorMessage,
    this.vehicles = const [],
  });

  bool get isAuthenticated => user != null;

  AuthState copyWith({
    bool? isLoading,
    AppUser? user,
    String? errorMessage,
    bool clearError = false,
    List<Vehicle>? vehicles,
  }) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      user: user ?? this.user,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      vehicles: vehicles ?? this.vehicles,
    );
  }
}

final authControllerProvider =
    StateNotifierProvider<AuthController, AuthState>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return AuthController(repository);
});

class AuthController extends StateNotifier<AuthState> {
  final AuthRepository _repository;

  AuthController(this._repository) : super(const AuthState()) {
    _restoreSession();
  }

  Future<void> _restoreSession() async {
    final user = await _repository.restoreSession();
    if (user != null) {
      state = state.copyWith(
        user: user,
        vehicles: _repository.userVehicles,
      );
    }
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }

  /// Driver Login via Supabase
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final user = await _repository.signInWithPassword(
        email: email,
        password: password,
      );
      state = state.copyWith(
        isLoading: false,
        user: user,
        vehicles: _repository.userVehicles,
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString().replaceAll('Exception:', '').trim(),
      );
      return false;
    }
  }

  /// Driver Sign Up via Supabase
  Future<bool> signUp({
    required String fullName,
    required String email,
    required String password,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final user = await _repository.signUp(
        email: email,
        password: password,
        fullName: fullName,
      );
      state = state.copyWith(
        isLoading: false,
        user: user,
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString().replaceAll('Exception:', '').trim(),
      );
      return false;
    }
  }

  /// Request Mobile OTP for Driver Sign Up
  Future<bool> sendPhoneOtp({
    required String phoneNumber,
    required String fullName,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final success = await _repository.sendPhoneOtp(
        phoneNumber: phoneNumber,
        fullName: fullName,
      );
      state = state.copyWith(isLoading: false);
      return success;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString().replaceAll('Exception:', '').trim(),
      );
      return false;
    }
  }

  /// Verify Mobile OTP and complete Driver Sign Up
  Future<bool> verifyPhoneOtp({
    required String phoneNumber,
    required String token,
    required String fullName,
    String? password,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final user = await _repository.verifyPhoneOtp(
        phoneNumber: phoneNumber,
        token: token,
        fullName: fullName,
        password: password,
      );
      state = state.copyWith(
        isLoading: false,
        user: user,
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString().replaceAll('Exception:', '').trim(),
      );
      return false;
    }
  }

  /// Complete Driver Onboarding: Saves Vehicle with Number Plate Photo & Verification Document Images (DL + Aadhaar/PAN)
  Future<bool> completeDriverRegistration({
    required String licensePlate,
    required String brand,
    required String model,
    required String phoneNumber,
    String vehicleType = 'Car',
    Uint8List? vehiclePhotoBytes,
    String? vehiclePhotoName,
    Uint8List? drivingLicenseBytes,
    String? drivingLicenseName,
    required String idDocumentType,
    Uint8List? idDocumentBytes,
    String? idDocumentName,
    String? drivingLicenseNumber,
    String? idDocumentNumber,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      // 1. Upload Vehicle Photo with number plate
      String? vehiclePhotoUrl;
      if (vehiclePhotoBytes != null) {
        vehiclePhotoUrl = await _repository.uploadDocument(
          bytes: vehiclePhotoBytes,
          fileName: vehiclePhotoName ?? 'vehicle_plate.jpg',
        );
      }

      // 2. Upload Driving Licence Image
      String? drivingLicenseUrl;
      if (drivingLicenseBytes != null) {
        drivingLicenseUrl = await _repository.uploadDocument(
          bytes: drivingLicenseBytes,
          fileName: drivingLicenseName ?? 'driving_licence.jpg',
        );
      }

      // 3. Upload Aadhaar / PAN Image
      String? idDocumentUrl;
      if (idDocumentBytes != null) {
        idDocumentUrl = await _repository.uploadDocument(
          bytes: idDocumentBytes,
          fileName: idDocumentName ?? '${idDocumentType.toLowerCase()}_doc.jpg',
        );
      }

      // 4. Save Vehicle in database
      final vehicle = await _repository.saveVehicle(
        licensePlate: licensePlate,
        brand: brand,
        model: model,
        phoneNumber: phoneNumber,
        vehiclePhotoUrl: vehiclePhotoUrl,
        vehicleType: vehicleType,
      );

      // 5. Update Driver Verification Profile in database
      await _repository.updateDriverDocuments(
        drivingLicenseNumber: drivingLicenseNumber,
        drivingLicenseUrl: drivingLicenseUrl,
        idDocumentType: idDocumentType,
        idDocumentNumber: idDocumentNumber,
        idDocumentUrl: idDocumentUrl,
      );

      state = state.copyWith(
        isLoading: false,
        user: _repository.currentUser,
        vehicles: [...state.vehicles, vehicle],
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString().replaceAll('Exception:', '').trim(),
      );
      return false;
    }
  }

  /// Save Car Details during onboarding (backward compatibility)
  Future<bool> saveCarDetails({
    required String licensePlate,
    required String brand,
    required String model,
    required String phoneNumber,
    String? vehiclePhotoUrl,
    String vehicleType = 'Car',
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final vehicle = await _repository.saveVehicle(
        licensePlate: licensePlate,
        brand: brand,
        model: model,
        phoneNumber: phoneNumber,
        vehiclePhotoUrl: vehiclePhotoUrl,
        vehicleType: vehicleType,
      );
      state = state.copyWith(
        isLoading: false,
        user: _repository.currentUser,
        vehicles: [...state.vehicles, vehicle],
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString().replaceAll('Exception:', '').trim(),
      );
      return false;
    }
  }

  /// Send password reset
  Future<bool> sendPasswordReset(String email) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await _repository.sendPasswordResetEmail(email);
      state = state.copyWith(isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString().replaceAll('Exception:', '').trim(),
      );
      return false;
    }
  }

  /// Update Driver Email
  Future<bool> updateEmail(String newEmail) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final updatedUser = await _repository.updateEmail(newEmail);
      state = state.copyWith(
        isLoading: false,
        user: updatedUser,
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString().replaceAll('Exception:', '').trim(),
      );
      return false;
    }
  }

  /// Update Driver Password
  Future<bool> updatePassword(String newPassword) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await _repository.updatePassword(newPassword);
      state = state.copyWith(isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString().replaceAll('Exception:', '').trim(),
      );
      return false;
    }
  }

  /// Log out
  Future<void> logout() async {
    state = state.copyWith(isLoading: true);
    await _repository.signOut();
    state = const AuthState();
  }
}
