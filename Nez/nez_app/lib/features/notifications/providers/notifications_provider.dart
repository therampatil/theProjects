import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/notification_model.dart';
import '../data/notification_api_client.dart';
import '../../../shared/services/api_client.dart';

final apiClientProvider = Provider<ApiClient>((ref) => ApiClient());

// ──────────────────────────────────────────────
// NOTIFICATIONS PROVIDER
// ──────────────────────────────────────────────

/// API Client Provider
final notificationApiClientProvider = Provider<NotificationApiClient>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return NotificationApiClient(apiClient);
});

/// Async provider to fetch notifications from backend
final remoteNotificationsProvider = FutureProvider<List<dynamic>>((ref) async {
  final apiClient = ref.watch(notificationApiClientProvider);
  try {
    final notifications = await apiClient.getNotifications(limit: 100);
    return notifications;
  } catch (e) {
    // Fallback to mock data if API fails
    return [];
  }
});

/// Local state provider for notifications (for now using mock data)
class NotificationsNotifier extends Notifier<List<NezNotification>> {
  @override
  List<NezNotification> build() {
    Future.microtask(refresh);
    return [];
  }

  void markRead(String id) {
    state = [
      for (final n in state)
        if (n.id == id) n.copyWith(isRead: true) else n,
    ];
    // Sync with backend asynchronously
    try {
      ref.read(notificationApiClientProvider).markAsRead(int.parse(id));
    } catch (_) {}
  }

  void markAllRead() {
    state = [for (final n in state) n.copyWith(isRead: true)];
    // Sync with backend asynchronously
    try {
      ref.read(notificationApiClientProvider).markAllAsRead();
    } catch (_) {}
  }

  void delete(String id) {
    state = [
      for (final n in state)
        if (n.id != id) n,
    ];
    // Sync with backend asynchronously
    try {
      ref.read(notificationApiClientProvider).deleteNotification(int.parse(id));
    } catch (_) {}
  }

  void deleteByDeepLink(String deepLink) {
    state = [
      for (final n in state)
        if (n.deepLink != deepLink) n,
    ];
  }

  void clearAll() {
    state = [];
    try {
      ref.read(notificationApiClientProvider).clearAll();
    } catch (_) {}
  }

  /// Refresh notifications from backend
  Future<void> refresh() async {
    try {
      final apiClient = ref.read(notificationApiClientProvider);
      final notifications = await apiClient.getNotifications(limit: 50);
      
      state = notifications.map((n) {
        return NezNotification(
          id: n.id.toString(),
          type: _parseType(n.type),
          title: n.title,
          body: n.body,
          timeAgo: _getTimeAgo(n.createdAt),
          isRead: n.isRead,
          sourceName: 'Nez', // Default source, can be updated if API provides source
          deepLink: n.deepLink,
          imageUrl: n.imageUrl,
          category: n.category,
        );
      }).toList();
    } catch (e) {
      // Future enhancements: could show error state. For now, keep current state.
    }
  }

  String _getTimeAgo(DateTime dateTime) {
    final difference = DateTime.now().toUtc().difference(dateTime.toUtc());
    if (difference.inDays > 1) return '${difference.inDays} days ago';
    if (difference.inDays == 1) return 'Yesterday';
    if (difference.inHours >= 1) return '${difference.inHours} hr ago';
    if (difference.inMinutes >= 1) return '${difference.inMinutes} min ago';
    return 'Just now';
  }

  NotificationType _parseType(String typeStr) {
    switch (typeStr.toLowerCase()) {
      case 'breaking_news': return NotificationType.breakingNews;
      case 'daily_12': return NotificationType.daily12;
      case 'followed_topic': return NotificationType.followedTopic;
      case 'perspective_update': return NotificationType.perspectiveUpdate;
      case 'poll_result': return NotificationType.pollResult;
      case 'weekly_recap': return NotificationType.weeklyRecap;
      case 'streak_reminder': return NotificationType.streakReminder;
      case 'saved_story_update': return NotificationType.savedStoryUpdate;
      case 'system': return NotificationType.system;
      default: return NotificationType.general;
    }
  }
}

final notificationsProvider =
    NotifierProvider<NotificationsNotifier, List<NezNotification>>(
      NotificationsNotifier.new,
    );

/// Count of unread notifications.
final unreadCountProvider = Provider<int>((ref) {
  return ref.watch(notificationsProvider).where((n) => !n.isRead).length;
});
