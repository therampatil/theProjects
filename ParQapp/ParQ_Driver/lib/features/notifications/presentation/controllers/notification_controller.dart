import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/config/supabase_config.dart';
import '../../domain/models/parq_notification.dart';

class NotificationState {
  final List<ParqNotification> notifications;
  final bool isLoading;

  const NotificationState({
    this.notifications = const [],
    this.isLoading = false,
  });

  int get unreadCount => notifications.where((n) => !n.isRead).length;

  NotificationState copyWith({
    List<ParqNotification>? notifications,
    bool? isLoading,
  }) {
    return NotificationState(
      notifications: notifications ?? this.notifications,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

final notificationControllerProvider =
    StateNotifierProvider<NotificationController, NotificationState>((ref) {
  return NotificationController();
});

class NotificationController extends StateNotifier<NotificationState> {
  NotificationController() : super(const NotificationState()) {
    loadNotifications();
  }

  /// Load user notifications from Supabase, or default welcome notice
  Future<void> loadNotifications() async {
    state = state.copyWith(isLoading: true);
    final client = SupabaseConfig.client;

    if (client != null && client.auth.currentUser != null) {
      try {
        final List<dynamic> rows = await client
            .from('notifications')
            .select()
            .eq('user_id', client.auth.currentUser!.id)
            .order('created_at', ascending: false);

        final notifs = rows.map((r) {
          return ParqNotification(
            id: r['id']?.toString() ?? '',
            title: r['title']?.toString() ?? 'Notification',
            message: r['message']?.toString() ?? '',
            timestamp: DateTime.tryParse(r['created_at']?.toString() ?? '') ??
                DateTime.now(),
            type: _parseType(r['type']?.toString()),
            isRead: r['is_read'] == true,
            actionRoute: r['action_route']?.toString(),
          );
        }).toList();

        state = state.copyWith(
          notifications: notifs,
          isLoading: false,
        );
        return;
      } catch (_) {
        // Fallback to default discovery welcome
      }
    }

    // Default discovery alert
    state = state.copyWith(
      notifications: [
        ParqNotification(
          id: 'welcome-discovery',
          title: 'Welcome to ParQ Discovery 🚗',
          message:
              'Discover verified parking locations, check rates, and get turn-by-turn directions across Pune.',
          timestamp: DateTime.now(),
          type: ParqNotificationType.general,
          isRead: false,
          actionRoute: '/home',
        ),
      ],
      isLoading: false,
    );
  }

  void addNotification(ParqNotification notification) {
    state = state.copyWith(
      notifications: [notification, ...state.notifications],
    );
    final client = SupabaseConfig.client;
    if (client != null && client.auth.currentUser != null) {
      try {
        client.from('notifications').insert({
          'id': notification.id,
          'user_id': client.auth.currentUser!.id,
          'title': notification.title,
          'message': notification.message,
          'type': notification.type.name,
          'is_read': notification.isRead,
          'action_route': notification.actionRoute,
        }).then((_) {}).catchError((_) {});
      } catch (_) {}
    }
  }

  void markAsRead(String id) {
    final updated = state.notifications.map((n) {
      if (n.id == id) {
        return n.copyWith(isRead: true);
      }
      return n;
    }).toList();
    state = state.copyWith(notifications: updated);

    final client = SupabaseConfig.client;
    if (client != null && client.auth.currentUser != null) {
      try {
        client
            .from('notifications')
            .update({'is_read': true})
            .eq('id', id)
            .then((_) {})
            .catchError((_) {});
      } catch (_) {}
    }
  }

  void markAllAsRead() {
    final updated =
        state.notifications.map((n) => n.copyWith(isRead: true)).toList();
    state = state.copyWith(notifications: updated);

    final client = SupabaseConfig.client;
    if (client != null && client.auth.currentUser != null) {
      try {
        client
            .from('notifications')
            .update({'is_read': true})
            .eq('user_id', client.auth.currentUser!.id)
            .then((_) {})
            .catchError((_) {});
      } catch (_) {}
    }
  }

  void deleteNotification(String id) {
    final updated = state.notifications.where((n) => n.id != id).toList();
    state = state.copyWith(notifications: updated);

    final client = SupabaseConfig.client;
    if (client != null && client.auth.currentUser != null) {
      try {
        client
            .from('notifications')
            .delete()
            .eq('id', id)
            .then((_) {})
            .catchError((_) {});
      } catch (_) {}
    }
  }

  void clearAll() {
    state = state.copyWith(notifications: []);

    final client = SupabaseConfig.client;
    if (client != null && client.auth.currentUser != null) {
      try {
        client
            .from('notifications')
            .delete()
            .eq('user_id', client.auth.currentUser!.id)
            .then((_) {})
            .catchError((_) {});
      } catch (_) {}
    }
  }

  static ParqNotificationType _parseType(String? typeStr) {
    switch (typeStr) {
      case 'promo':
        return ParqNotificationType.promo;
      case 'booking':
        return ParqNotificationType.booking;
      case 'gateAlert':
        return ParqNotificationType.gateAlert;
      default:
        return ParqNotificationType.general;
    }
  }
}
