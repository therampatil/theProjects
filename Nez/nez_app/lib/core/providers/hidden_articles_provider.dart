import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Tracks article IDs the user has hidden via "Report" or "Not interested".
/// Persists only for the current app session (no local storage needed —
/// a refresh will bring articles back, which is fine).

final hiddenArticlesProvider =
    StateNotifierProvider<HiddenArticlesNotifier, Set<int>>(
  (ref) => HiddenArticlesNotifier(),
);

class HiddenArticlesNotifier extends StateNotifier<Set<int>> {
  HiddenArticlesNotifier() : super({});

  /// Hides [articleId] immediately.
  void hide(int articleId) {
    state = {...state, articleId};
  }

  /// Un-hides [articleId] (e.g. after an undo action).
  void unhide(int articleId) {
    state = {...state}..remove(articleId);
  }
}
