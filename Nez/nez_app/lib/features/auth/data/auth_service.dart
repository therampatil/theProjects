import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'google_signin_service.dart';

/// Result of a manual email/password signup.
class SignupResult {
  SignupResult({
    required this.needsEmailVerification,
    required this.email,
  });

  final bool needsEmailVerification;
  final String email;
}

/// Central auth service wrapping FirebaseAuth and syncing with the backend.
class AuthService {
  AuthService({required Dio dio})
    : _dio = dio,
      _googleSignInService = GoogleSignInService();

  final Dio _dio;
  final GoogleSignInService _googleSignInService;

  // ── Sync with backend ──────────────────────────────────────

  /// Syncs the current Firebase user with the PostgreSQL backend.
  Future<void> _syncWithBackend() async {
    final token = await FirebaseAuth.instance.currentUser?.getIdToken();
    if (token == null) return;
    
    // We hit the backend /auth/sync endpoint. The api_client handles injecting the Bearer token.
    await _dio.post('/auth/sync');
  }

  // ── API calls ──────────────────────────────────────────────

  /// Register a new user. Returns a [SignupResult] describing next steps.
  Future<SignupResult> signup({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      final userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      // Update display name
      await userCredential.user?.updateDisplayName(name);

      if (userCredential.user != null && !userCredential.user!.emailVerified) {
        await userCredential.user!.sendEmailVerification();
      }

      await _syncWithBackend();

      // Update name on backend (token might not reflect it immediately)
      try {
        await _dio.patch('/users/me', data: {'username': name});
      } catch (e) {
        debugPrint('[AuthService] Failed to patch username: $e');
      }

      return SignupResult(
        needsEmailVerification: !(userCredential.user?.emailVerified ?? false),
        email: email,
      );
    } catch (e) {
      rethrow;
    }
  }

  /// Request a new verification email for [email].
  Future<void> resendVerification({required String email}) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null && !user.emailVerified) {
      await user.sendEmailVerification();
    }
  }

  /// Send a password reset email via Firebase.
  Future<void> sendPasswordResetEmail({required String email}) async {
    await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
  }

  /// Authenticate an existing user.
  Future<void> login({
    required String email,
    required String password,
  }) async {
    final result = await FirebaseAuth.instance.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    
    if (result.user != null && !result.user!.emailVerified) {
      throw Exception("Please verify your email before logging in.");
    }
    
    await _syncWithBackend();
  }

  /// Fetch the current user's profile (requires a valid stored token).
  Future<Map<String, dynamic>> fetchCurrentUser() async {
    final response = await _dio.get('/users/me');
    return response.data as Map<String, dynamic>;
  }

  /// Clear local session.
  Future<void> logout() async {
    await FirebaseAuth.instance.signOut();
    await _googleSignInService.signOut();
  }

  /// Sign in with Google and authenticate with backend.
  Future<void> signInWithGoogle() async {
    final googleResult = await _googleSignInService.signInWithGoogle();
    if (googleResult == null) return; // User canceled

    // Create a new credential
    final credential = GoogleAuthProvider.credential(
      accessToken: googleResult.accessToken,
      idToken: googleResult.idToken,
    );
    
    // Once signed in, return the UserCredential
    await FirebaseAuth.instance.signInWithCredential(credential);
    
    // Sync with backend to ensure the user is in the Postgres DB
    await _syncWithBackend();
  }
}
