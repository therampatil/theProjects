import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'dart:io';
import 'dart:async';
import 'dart:convert';
import '../../routes/app_router.dart';

/// Top-level function for background message handling
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  debugPrint('Background message received: ${message.messageId}');
}

/// Notification channel definitions for Android
class _NezChannel {
  final String id;
  final String name;
  final String description;
  final Importance importance;

  const _NezChannel({
    required this.id,
    required this.name,
    required this.description,
    this.importance = Importance.defaultImportance,
  });
}

class FCMService {
  static final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  static final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  static String? _token;
  static final StreamController<String> _tokenRefreshController =
      StreamController<String>.broadcast();

  static Stream<String> get onTokenRefresh => _tokenRefreshController.stream;

  /// All Android notification channels
  static const List<_NezChannel> _channels = [
    _NezChannel(
      id: 'nez_breaking',
      name: 'Breaking News',
      description: 'Critical breaking news alerts',
      importance: Importance.max,
    ),
    _NezChannel(
      id: 'nez_morning',
      name: 'Morning Briefing',
      description: 'Daily morning news summary at 6 AM',
      importance: Importance.high,
    ),
    _NezChannel(
      id: 'nez_afternoon',
      name: 'Afternoon Check-in',
      description: 'Midday trending stories',
    ),
    _NezChannel(
      id: 'nez_streak',
      name: 'Streak Reminders',
      description: 'Keep your reading streak alive',
    ),
    _NezChannel(
      id: 'nez_weekly',
      name: 'Weekly Recap',
      description: 'Sunday weekly summary',
    ),
    _NezChannel(
      id: 'nez_followed',
      name: 'Followed Stories',
      description: 'Updates on stories you follow',
      importance: Importance.high,
    ),
    _NezChannel(
      id: 'nez_general_high',
      name: 'General',
      description: 'Other notifications',
      importance: Importance.high,
    ),
  ];

  /// Map backend category to Android channel ID
  static String _channelForCategory(String? category) {
    switch (category) {
      case 'breaking':
        return 'nez_breaking';
      case 'daily12':
        return 'nez_morning';
      case 'afternoon':
        return 'nez_afternoon';
      case 'streak':
        return 'nez_streak';
      case 'weekly_recap':
        return 'nez_weekly';
      case 'followed_topic':
        return 'nez_followed';
      case 'worth_your_time':
        return 'nez_followed';
      default:
        return 'nez_general_high';
    }
  }

  /// Human-readable channel name for a given channel ID
  static String _channelName(String channelId) {
    return _channels
        .firstWhere((c) => c.id == channelId,
            orElse: () => _channels.last)
        .name;
  }

  /// Initialize Firebase Cloud Messaging
  static Future<void> initialize() async {
    // Request permission for push notifications
    NotificationSettings settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );
    debugPrint('FCM permission: ${settings.authorizationStatus}');

    // Set up local notifications
    const AndroidInitializationSettings initAndroid =
        AndroidInitializationSettings('@mipmap/launcher_icon');
    const DarwinInitializationSettings initIOS = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    const InitializationSettings initSettings = InitializationSettings(
      android: initAndroid,
      iOS: initIOS,
    );

    await _localNotifications.initialize(
      settings: initSettings,
      onDidReceiveNotificationResponse: (response) {
        if (response.payload != null) {
          try {
            final data =
                jsonDecode(response.payload!) as Map<String, dynamic>;
            _handleNotificationData(data);
          } catch (e) {
            debugPrint('Error parsing notification payload: $e');
          }
        }
      },
    );

    // Create all Android notification channels
    if (Platform.isAndroid) {
      final androidPlugin = _localNotifications
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();
      if (androidPlugin != null) {
        for (final ch in _channels) {
          await androidPlugin.createNotificationChannel(
            AndroidNotificationChannel(
              ch.id,
              ch.name,
              description: ch.description,
              importance: ch.importance,
            ),
          );
        }
      }
    }

    // Get FCM token
    _token = await _messaging.getToken();
    debugPrint('FCM Token: $_token');

    // Listen for token refresh
    _messaging.onTokenRefresh.listen((newToken) {
      _token = newToken;
      _tokenRefreshController.add(newToken);
    });

    // Set up foreground message handler
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

    // Set up background message handler
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    // Handle notification taps when app is in background/terminated
    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      _handleNotificationData(message.data);
    });

    // Check if app was opened from a notification
    RemoteMessage? initialMessage = await _messaging.getInitialMessage();
    if (initialMessage != null) {
      _handleNotificationData(initialMessage.data);
    }
  }

  static String? get token => _token;

  static final Map<String, DateTime> _recentlyShownNotifications = {};

  static bool _isDuplicateNotification(String? title, String? body) {
    if (title == null && body == null) return false;
    final key = '${title ?? ""}|${body ?? ""}';
    final now = DateTime.now();

    // Clean up older entries
    _recentlyShownNotifications.removeWhere((_, time) => now.difference(time).inSeconds > 30);

    if (_recentlyShownNotifications.containsKey(key)) {
      final lastShown = _recentlyShownNotifications[key]!;
      if (now.difference(lastShown).inSeconds < 10) {
        debugPrint('[FCM] Suppressing duplicate notification within 10s: $title');
        return true;
      }
    }
    _recentlyShownNotifications[key] = now;
    return false;
  }

  /// Handle foreground messages by showing a local notification
  static void _handleForegroundMessage(RemoteMessage message) {
    debugPrint('Foreground FCM: ${message.notification?.title}');
    final notification = message.notification;
    final title = notification?.title ?? message.data['title'] ?? 'Nez';
    final body = notification?.body ?? message.data['body'] ?? 'You have a new notification';

    // Suppress duplicates within 10 seconds
    if (_isDuplicateNotification(title, body)) {
      return;
    }

    final category = message.data['category'];
    final channelId = _channelForCategory(category);
    final channelName = _channelName(channelId);
    // Use deterministic ID so identical notifications update in-place instead of stacking
    final notifId = '$title|$body'.hashCode.abs() % 100000;

    _localNotifications.show(
      id: notifId,
      title: title,
      body: body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          channelId,
          channelName,
          channelDescription: 'Nez notification',
          importance: Importance.max,
          priority: Priority.high,
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      payload: jsonEncode(message.data),
    );
  }

  /// Show a local notification directly (bypasses FCM, for testing)
  static Future<void> showTestNotification() async {
    await _localNotifications.show(
      id: DateTime.now().millisecondsSinceEpoch.remainder(100000),
      title: 'Test Push Notification 🚀',
      body: 'This is a test push notification from Nez!',
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'nez_general',
          'General',
          channelDescription: 'Nez notification',
          importance: Importance.max,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
    );
  }

  static String? _pendingDeepLink;

  /// Handle notification routing based on payload data
  static void _handleNotificationData(Map<String, dynamic> data) {
    debugPrint('[FCMService] Handling notification data: $data');
    String? deepLink = data['deep_link'];

    if (deepLink == null || deepLink.trim().isEmpty) {
      final articleId = data['article_id'] ?? data['articleId'] ?? data['news_id'] ?? data['id'];
      if (articleId != null && articleId.toString().isNotEmpty) {
        deepLink = '/article/$articleId';
      }
    }

    if (deepLink == null || deepLink.trim().isEmpty) {
      // If it's a news/breaking category without explicit link, default to home feed
      final category = data['category']?.toString();
      if (category == 'breaking' || category == 'news' || category == 'daily12') {
        deepLink = '/home';
      } else {
        return;
      }
    }

    final context = rootNavigatorKey.currentContext;
    if (context == null) {
      debugPrint('[FCMService] Navigation context not yet ready, queuing pending deep link: $deepLink');
      _pendingDeepLink = deepLink;
      return;
    }

    debugPrint('[FCMService] Navigating immediately to deep link: $deepLink');
    context.push(deepLink);
  }

  /// Called after root navigation context is mounted to execute any queued notification tap
  static void checkPendingNavigation() {
    if (_pendingDeepLink != null) {
      final context = rootNavigatorKey.currentContext;
      if (context != null) {
        final link = _pendingDeepLink!;
        _pendingDeepLink = null;
        debugPrint('[FCMService] Executing queued pending deep link: $link');
        context.push(link);
      }
    }
  }

  static Future<void> subscribeToTopic(String topic) async {
    await _messaging.subscribeToTopic(topic);
  }

  static Future<void> unsubscribeFromTopic(String topic) async {
    await _messaging.unsubscribeFromTopic(topic);
  }

  static Future<void> deleteToken() async {
    await _messaging.deleteToken();
    _token = null;
  }
}
