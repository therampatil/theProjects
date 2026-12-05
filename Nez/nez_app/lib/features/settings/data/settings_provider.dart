import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/services/api_client.dart';

class QuietHours {
  final String start;
  final String end;
  
  QuietHours({required this.start, required this.end});
  
  factory QuietHours.fromJson(Map<String, dynamic> json) {
    return QuietHours(
      start: json['quiet_hours_start'] as String,
      end: json['quiet_hours_end'] as String,
    );
  }
}

class QuietHoursNotifier extends StateNotifier<AsyncValue<QuietHours?>> {
  final Dio _dio;

  QuietHoursNotifier(this._dio) : super(AsyncValue.loading()) {
    fetchQuietHours();
  }

  Future<void> fetchQuietHours() async {
    try {
      final res = await _dio.get('/users/me/quiet-hours');
      final qh = QuietHours.fromJson(res.data);
      state = AsyncValue.data(qh);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> updateQuietHours(String start, String end) async {
    try {
      final res = await _dio.patch(
        '/users/me/quiet-hours',
        data: {
          'quiet_hours_start': start,
          'quiet_hours_end': end,
        },
      );
      final qh = QuietHours.fromJson(res.data);
      state = AsyncValue.data(qh);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }
}

final quietHoursProvider = StateNotifierProvider<QuietHoursNotifier, AsyncValue<QuietHours?>>((ref) {
  final dio = ref.watch(apiClientProvider).client;
  return QuietHoursNotifier(dio);
});


// ──────────────────────────────────────────────
// NOTIFICATION PREFERENCES
// ──────────────────────────────────────────────

class NotifPrefs {
  final bool morning;
  final bool afternoon;
  final bool streak;
  final bool weekly;
  final bool followed;

  NotifPrefs({
    required this.morning,
    required this.afternoon,
    required this.streak,
    required this.weekly,
    required this.followed,
  });

  factory NotifPrefs.fromJson(Map<String, dynamic> json) {
    return NotifPrefs(
      morning: json['notif_morning'] as bool? ?? true,
      afternoon: json['notif_afternoon'] as bool? ?? true,
      streak: json['notif_streak'] as bool? ?? true,
      weekly: json['notif_weekly'] as bool? ?? true,
      followed: json['notif_followed'] as bool? ?? true,
    );
  }

  NotifPrefs copyWith({
    bool? morning,
    bool? afternoon,
    bool? streak,
    bool? weekly,
    bool? followed,
  }) {
    return NotifPrefs(
      morning: morning ?? this.morning,
      afternoon: afternoon ?? this.afternoon,
      streak: streak ?? this.streak,
      weekly: weekly ?? this.weekly,
      followed: followed ?? this.followed,
    );
  }
}

class NotifPrefsNotifier extends StateNotifier<AsyncValue<NotifPrefs>> {
  final Dio _dio;

  NotifPrefsNotifier(this._dio) : super(AsyncValue.loading()) {
    fetch();
  }

  Future<void> fetch() async {
    try {
      final res = await _dio.get('/users/me/notif-prefs');
      state = AsyncValue.data(NotifPrefs.fromJson(res.data));
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> update({
    bool? morning,
    bool? afternoon,
    bool? streak,
    bool? weekly,
    bool? followed,
  }) async {
    final payload = <String, dynamic>{};
    if (morning != null) payload['notif_morning'] = morning;
    if (afternoon != null) payload['notif_afternoon'] = afternoon;
    if (streak != null) payload['notif_streak'] = streak;
    if (weekly != null) payload['notif_weekly'] = weekly;
    if (followed != null) payload['notif_followed'] = followed;

    if (payload.isEmpty) return;

    // Optimistic update
    final current = state.valueOrNull;
    if (current != null) {
      state = AsyncValue.data(current.copyWith(
        morning: morning,
        afternoon: afternoon,
        streak: streak,
        weekly: weekly,
        followed: followed,
      ));
    }

    try {
      final res = await _dio.patch('/users/me/notif-prefs', data: payload);
      state = AsyncValue.data(NotifPrefs.fromJson(res.data));
    } catch (e, st) {
      // Revert on failure
      if (current != null) state = AsyncValue.data(current);
      state = AsyncValue.error(e, st);
    }
  }
}

final notifPrefsProvider = StateNotifierProvider<NotifPrefsNotifier, AsyncValue<NotifPrefs>>((ref) {
  final dio = ref.watch(apiClientProvider).client;
  return NotifPrefsNotifier(dio);
});
