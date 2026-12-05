import 'package:dio/dio.dart';
import 'preferences2_provider.dart';

/// Handles saving and loading additional user preferences via the backend API.
class Preferences2Service {
  Preferences2Service({required Dio dio}) : _dio = dio;

  final Dio _dio;

  /// Save the user's goal and field of interest.
  Future<void> savePreferences(String goal, String fieldOfInterest) async {
    await _dio.put('/users/me/preferences2', data: {
      'goal': goal,
      'field_of_interest': fieldOfInterest,
    });
  }

  /// Fetch the user's stored additional preferences.
  Future<UserPreferences2?> fetchPreferences() async {
    try {
      final response = await _dio.get('/users/me/preferences2');
      final data = response.data as Map<String, dynamic>;
      return UserPreferences2.fromJson(data);
    } catch (e) {
      // Return null if not found or error
      return null;
    }
  }
}
