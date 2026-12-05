import 'package:firebase_auth/firebase_auth.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/auth_service.dart';
import '../data/auth_state.dart';
import '../../../shared/services/api_client.dart';
import '../../notifications/providers/notifications_provider.dart' hide apiClientProvider;
import '../../../core/services/fcm_token_registration_service.dart';
import '../../../core/services/fcm_service.dart';

/// Global Riverpod provider for authentication state.
final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final apiClient = ref.read(apiClientProvider);
  final notificationClient = ref.read(notificationApiClientProvider);
  final fcmRegService = FCMTokenRegistrationService(notificationClient);

  final notifier = AuthNotifier(
    authService: AuthService(dio: apiClient.client),
    fcmRegistrationService: fcmRegService,
  );
  
  // Call initialization logic on boot
  notifier.initialize();
  
  return notifier;
});

/// Tracks whether the user just signed up and needs to set preferences.
final needsPreferencesProvider = StateProvider<bool>((ref) => false);

/// Manages authentication lifecycle: boot check, signup, login, logout.
class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier({
    required AuthService authService,
    required FCMTokenRegistrationService fcmRegistrationService,
  })  : _authService = authService,
        _fcmRegistrationService = fcmRegistrationService,
        super(
          FirebaseAuth.instance.currentUser != null
              ? AuthState(
                  isAuthenticated: true,
                  isLoading: false,
                  email: FirebaseAuth.instance.currentUser!.email,
                  username: FirebaseAuth.instance.currentUser!.displayName,
                )
              : const AuthState(
                  isAuthenticated: false,
                  isLoading: false,
                ),
        ) {
    // Listen to FCM token refreshes and register if authenticated
    FCMService.onTokenRefresh.listen((_) {
      if (state.isAuthenticated) {
        _fcmRegistrationService.registerTokenIfAvailable();
      }
    });
  }

  final AuthService _authService;
  final FCMTokenRegistrationService _fcmRegistrationService;

  Future<void> initialize() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      // Sync user profile and FCM token in background without blocking UI
      _syncSessionInBackground();
    } else {
      _handleSessionEnded();
    }
    
    // Optional: listen to stream for forced logouts
    FirebaseAuth.instance.userChanges().listen((firebaseUser) {
      if (firebaseUser == null && state.isAuthenticated) {
        _handleSessionEnded();
      }
    });
  }

  Future<void> _syncSessionInBackground() async {
    try {
      final user = await _authService.fetchCurrentUser();
      state = state.copyWith(
        isAuthenticated: true,
        isLoading: false,
        email: user['email'] as String? ?? state.email,
        userId: user['id'] as int? ?? state.userId,
        username: user['username'] as String? ?? state.username,
        clearError: true,
        needsEmailVerification: false,
        clearPendingVerification: true,
      );
      _fcmRegistrationService.registerTokenIfAvailable();
    } catch (e) {
      debugPrint('[AuthNotifier] Error fetching user from backend: $e');
      if (e is DioException && e.response?.statusCode == 401) {
        await logout();
      }
    }
  }

  Future<void> _handleSessionEstablished() async {
    try {
      final user = await _authService.fetchCurrentUser();
      state = state.copyWith(
        isAuthenticated: true,
        isLoading: false,
        email: user['email'] as String?,
        userId: user['id'] as int?,
        username: user['username'] as String?,
        clearError: true,
        needsEmailVerification: false,
        clearPendingVerification: true,
      );
      _fcmRegistrationService.registerTokenIfAvailable();
    } catch (e) {
      debugPrint('[AuthNotifier] Error fetching user from backend: $e');
      // If unauthorized, clear token and logout
      if (e is DioException && e.response?.statusCode == 401) {
        await logout();
      } else {
        // Network error, but still logged in locally
        state = state.copyWith(
          isAuthenticated: true,
          isLoading: false,
          clearError: true,
        );
      }
    }
  }

  void _handleSessionEnded() {
    state = state.copyWith(
      isAuthenticated: false,
      isLoading: false,
      clearEmail: true,
      clearUserId: true,
      clearUsername: true,
    );
  }

  // ── Signup & Login ─────────────────────────────────────────────────

  Future<void> signup({required String email, required String password, required String name}) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final result = await _authService.signup(email: email, password: password, name: name);
      if (result.needsEmailVerification) {
        state = state.copyWith(
          isLoading: false,
          needsEmailVerification: true,
          pendingVerificationEmail: result.email,
          pendingVerificationPassword: password,
        );
      } else {
        await _handleSessionEstablished();
      }
    } catch (e) {
      debugPrint('[AuthNotifier] signup error: $e');
      state = state.copyWith(
        isLoading: false,
        errorMessage: _extractErrorFromDynamic(e),
      );
    }
  }

  Future<void> login({required String email, required String password}) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await _authService.login(email: email, password: password);
      await _handleSessionEstablished();
    } catch (e) {
      debugPrint('[AuthNotifier] login error: $e');
      state = state.copyWith(
        isLoading: false,
        errorMessage: _extractErrorFromDynamic(e),
      );
    }
  }

  Future<void> resendVerification() async {
    final email = state.pendingVerificationEmail;
    if (email == null) return;
    
    state = state.copyWith(clearError: true);
    try {
      await _authService.resendVerification(email: email);
    } catch (e) {
      debugPrint('[AuthNotifier] resendVerification error: $e');
      state = state.copyWith(errorMessage: _extractErrorFromDynamic(e));
    }
  }

  Future<String?> sendPasswordResetEmail({required String email}) async {
    try {
      await _authService.sendPasswordResetEmail(email: email);
      return null;
    } catch (e) {
      debugPrint('[AuthNotifier] sendPasswordResetEmail error: $e');
      return _extractErrorFromDynamic(e);
    }
  }
  void clearPendingVerification() {
    state = state.copyWith(
      needsEmailVerification: false,
      clearPendingVerification: true,
      clearError: true,
    );
  }

  // ── Google Sign-In ─────────────────────────────────────────

  Future<void> signInWithGoogle() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await _authService.signInWithGoogle();
      await _handleSessionEstablished();
    } catch (e) {
      debugPrint('[AuthNotifier] Google sign-in error: $e');
      state = state.copyWith(
        isLoading: false,
        errorMessage: _extractErrorFromDynamic(e),
      );
    }
  }

  // ── Account management ─────────────────────────────────────
  
  Future<String?> updateUsername(Dio dio, String newName) async {
    try {
      final response = await dio.patch(
        '/users/me',
        data: {'username': newName.trim()},
      );
      final updated = response.data['username'] as String?;
      state = state.copyWith(username: updated);
      return null;
    } on DioException catch (e) {
      return _extractErrorFromDynamic(e);
    } catch (e) {
      return 'Unexpected error: $e';
    }
  }

  Future<String?> changeEmail(Dio dio, String newEmail, String password) async {
    return 'Not implemented on new backend yet';
  }

  Future<String?> changePassword(Dio dio, String currentPwd, String newPwd) async {
    return 'Not implemented on new backend yet';
  }

  // ── Delete account ─────────────────────────────────────────

  Future<String?> deleteAccount(Dio dio) async {
    try {
      await _fcmRegistrationService.unregisterToken();
      await dio.delete('/users/me');
      await _authService.logout();
      _handleSessionEnded();
      return null;
    } on DioException catch (e) {
      return _extractErrorFromDynamic(e);
    } catch (e) {
      return 'Unexpected error: $e';
    }
  }

  // ── Profile photo (local) ──────────────────────────────────

  void updateProfilePhoto(String assetPath) {
    state = state.copyWith(profilePhoto: assetPath);
  }

  // ── Logout ─────────────────────────────────────────────────

  Future<void> logout() async {
    await _fcmRegistrationService.unregisterToken();
    await _authService.logout();
    _handleSessionEnded();
  }

  // ── Helpers ────────────────────────────────────────────────

  void clearError() => state = state.copyWith(clearError: true);

  String _extractErrorFromDynamic(dynamic e) {
    if (e is DioException) {
      if (e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        return 'Unable to reach the server. Check your connection.';
      }
      final data = e.response?.data;
      if (data is Map && data.containsKey('detail')) {
        return data['detail'].toString();
      }
    }
    
    if (e is FirebaseAuthException) {
      switch (e.code) {
        case 'invalid-credential':
          return 'Invalid email or password.';
        case 'user-disabled':
          return 'This account has been disabled.';
        case 'user-not-found':
          return 'No account found with this email.';
        case 'wrong-password':
          return 'Incorrect password.';
        case 'email-already-in-use':
          return 'An account already exists for this email.';
        case 'operation-not-allowed':
          return 'This sign-in method is disabled.';
        case 'weak-password':
          return 'Please choose a stronger password.';
        case 'invalid-email':
          return 'Please enter a valid email address.';
        case 'network-request-failed':
          return 'Network error. Please check your internet connection and try again.';
        default:
          return e.message ?? 'An authentication error occurred.';
      }
    }
    
    if (e is Exception) {
      final msg = e.toString();
      if (msg.startsWith('Exception: ')) {
        return msg.substring(11);
      }
      return msg;
    }

    return 'Something went wrong. Please try again.';
  }
}
