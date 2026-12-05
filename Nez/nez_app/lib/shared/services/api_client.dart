import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Optional compile-time override:
/// flutter run --dart-define=NEZ_API_BASE_URL=https://nez-uudt.onrender.com
const String _baseUrlFromEnv = String.fromEnvironment('NEZ_API_BASE_URL');

/// Default backend URL used when no dart-define override is provided.
const String _defaultBaseUrl = 'https://nez-uudt.onrender.com'; // Points to Render backend

String _resolveBaseUrl() {
  final candidate = _baseUrlFromEnv.trim();
  if (candidate.isNotEmpty) {
    return candidate;
  }
  return _defaultBaseUrl;
}

/// Riverpod provider — single Dio-based API client for the entire app.
final apiClientProvider = Provider<ApiClient>((ref) => ApiClient());

/// Central HTTP client.
///
/// • Reads the stored JWT from Supabase on every request and attaches `Authorization: Bearer`.
/// • If the backend returns 401, the error interceptor invokes [onUnauthorized]
///   so the auth layer can clear state and redirect to the login screen.
/// • [warmUp] pings the root endpoint to wake the Render free-tier server
///   before the user hits a real request — avoids visible cold-start delays.
class ApiClient {
  ApiClient()
    : _dio = Dio(
        BaseOptions(
          baseUrl: _resolveBaseUrl(),
          // Reasonable defaults: 15s to connect, 30s to receive.
          // For slow endpoints (e.g. AI analysis), override per-request.
          connectTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 30),
        ),
      ) {
    _dio.interceptors.add(_authInterceptor());
    // Logging is intentionally removed in production builds for performance.
    // Re-enable for debugging: _dio.interceptors.add(LogInterceptor(...));
    assert(() {
      _dio.interceptors.add(
        LogInterceptor(requestBody: false, responseBody: false),
      );
      return true;
    }());
  }

  final Dio _dio;

  Dio get client => _dio;

  /// Callback invoked when any request receives a 401 Unauthorized response.
  /// Set this from the auth layer to trigger auto-logout + redirect.
  void Function()? onUnauthorized;

  /// Pings the root endpoint to wake the Render free-tier server.
  ///
  /// Call this early in the app lifecycle (e.g. in [main] or just after login)
  /// so the server is warm by the time the user reaches the feed screen.
  /// Uses a longer timeout (60s) since the purpose is to wait out the cold start.
  /// Errors are silently swallowed — this is a best-effort optimisation only.
  Future<void> warmUp() async {
    try {
      await _dio.get(
        '/',
        options: Options(
          // Cold starts take 30-60s — we need to wait that out.
          sendTimeout: const Duration(seconds: 60),
          receiveTimeout: const Duration(seconds: 90),
        ),
      );
    } catch (_) {
      // Intentionally silent — warm-up is fire-and-forget.
    }
  }

  /// Attach Bearer token to every outgoing request (if one exists).
  InterceptorsWrapper _authInterceptor() {
    return InterceptorsWrapper(
      onRequest: (options, handler) async {
        try {
          final token = await FirebaseAuth.instance.currentUser?.getIdToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
        } catch (e) {
          // If network is offline or Firebase fails to refresh token, proceed without token or log error.
        }
        handler.next(options);
      },
      onError: (error, handler) {
        if (error.response?.statusCode == 401) {
          onUnauthorized?.call();
        }
        handler.next(error);
      },
    );
  }
}
