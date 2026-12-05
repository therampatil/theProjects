import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Tracks YouTube video IDs the user has hidden via "Report" or "Not interested".
/// Persists only for the current app session.
final hiddenVideosProvider =
    StateNotifierProvider<HiddenVideosNotifier, Set<String>>(
  (ref) => HiddenVideosNotifier(),
);

class HiddenVideosNotifier extends StateNotifier<Set<String>> {
  HiddenVideosNotifier() : super({});

  /// Hides [videoId] immediately.
  void hide(String videoId) {
    state = {...state, videoId};
  }

  /// Un-hides [videoId]
  void unhide(String videoId) {
    state = {...state}..remove(videoId);
  }
}
