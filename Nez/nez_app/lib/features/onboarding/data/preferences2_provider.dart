import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/services/api_client.dart';
import '../../../core/services/fcm_service.dart';
import 'preferences2_service.dart';

/// Riverpod provider for [Preferences2Service].
final preferences2ServiceProvider = Provider<Preferences2Service>((ref) {
  final apiClient = ref.read(apiClientProvider);
  return Preferences2Service(dio: apiClient.client);
});

/// Model for additional preferences
class UserPreferences2 {
  UserPreferences2({
    required this.goal,
    required this.fieldOfInterest,
  });

  final String goal;
  final String fieldOfInterest;

  Map<String, dynamic> toJson() => {
    'goal': goal,
    'field_of_interest': fieldOfInterest,
  };

  factory UserPreferences2.fromJson(Map<String, dynamic> json) {
    return UserPreferences2(
      goal: json['goal'] as String? ?? '',
      fieldOfInterest: json['field_of_interest'] as String? ?? '',
    );
  }
}

/// State notifier for additional preferences.
class Preferences2Notifier extends StateNotifier<AsyncValue<UserPreferences2?>> {
  Preferences2Notifier(this._service) : super(AsyncValue.data(null)) {
    load();
  }

  final Preferences2Service _service;

  /// Load additional preferences from the backend.
  Future<void> load() async {
    state = AsyncValue.loading();
    try {
      final prefs = await _service.fetchPreferences();
      state = AsyncValue.data(prefs);
    } catch (e, st) {
      debugPrint('[Preferences2Notifier] load error: $e');
      state = AsyncValue.error(e, st);
    }
  }

  /// Save new additional preferences to the backend.
  Future<void> save(String goal, String field) async {
    try {
      final oldPrefs = state.valueOrNull;
      await _service.savePreferences(goal, field);
      state = AsyncValue.data(UserPreferences2(
        goal: goal,
        fieldOfInterest: field,
      ));

      // Handle FCM Topic Subscriptions
      if (oldPrefs?.goal != null && oldPrefs!.goal != goal) {
        await FCMService.unsubscribeFromTopic('goal_${oldPrefs.goal}');
      }
      if (oldPrefs?.goal != goal) {
        await FCMService.subscribeToTopic('goal_$goal');
      }

      if (oldPrefs?.fieldOfInterest != null && oldPrefs!.fieldOfInterest != field) {
        await FCMService.unsubscribeFromTopic('field_${oldPrefs.fieldOfInterest}');
      }
      if (oldPrefs?.fieldOfInterest != field) {
        await FCMService.subscribeToTopic('field_$field');
      }
    } catch (e, st) {
      debugPrint('[Preferences2Notifier] save error: $e');
      state = AsyncValue.error(e, st);
    }
  }
}

/// Global provider for the user's additional preferences.
final preferences2Provider =
    StateNotifierProvider<Preferences2Notifier, AsyncValue<UserPreferences2?>>(
  (ref) {
    final service = ref.read(preferences2ServiceProvider);
    return Preferences2Notifier(service);
  },
);
