import '../../../shared/services/api_client.dart';

class NotificationModel {
  final int id;
  final int userId;
  final String type;
  final String title;
  final String body;
  final String? imageUrl;
  final String? deepLink;
  final String priority;
  final String category;
  final bool isRead;
  final String? metadataPayload;
  final DateTime? scheduledAt;
  final DateTime createdAt;

  NotificationModel({
    required this.id,
    required this.userId,
    required this.type,
    required this.title,
    required this.body,
    this.imageUrl,
    this.deepLink,
    required this.priority,
    required this.category,
    required this.isRead,
    this.metadataPayload,
    this.scheduledAt,
    required this.createdAt,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'],
      userId: json['user_id'],
      type: json['type'],
      title: json['title'],
      body: json['body'],
      imageUrl: json['image_url'],
      deepLink: json['deep_link'],
      priority: json['priority'] ?? 'normal',
      category: json['category'] ?? 'general',
      isRead: json['is_read'] ?? false,
      metadataPayload: json['metadata_payload'],
      scheduledAt: json['scheduled_at'] != null ? DateTime.parse(json['scheduled_at']) : null,
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'type': type,
      'title': title,
      'body': body,
      'image_url': imageUrl,
      'deep_link': deepLink,
      'priority': priority,
      'category': category,
      'is_read': isRead,
      'metadata_payload': metadataPayload,
      'scheduled_at': scheduledAt?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
    };
  }
}

class NotificationApiClient {
  final ApiClient _apiClient;

  NotificationApiClient(this._apiClient);

  /// Register FCM token with backend
  Future<void> registerFCMToken(String token, {String? deviceId}) async {
    try {
      final payload = <String, dynamic>{'token': token};
      if (deviceId != null) payload['device_id'] = deviceId;
      await _apiClient.client.post(
        '/notifications/fcm-token',
        data: payload,
      );
    } catch (e) {
      throw Exception('Failed to register FCM token: $e');
    }
  }

  /// Delete FCM token from backend
  Future<void> deleteFCMToken(String token) async {
    try {
      await _apiClient.client.delete('/notifications/fcm-token/$token');
    } catch (e) {
      throw Exception('Failed to delete FCM token: $e');
    }
  }

  /// Trigger a test push notification
  Future<void> testPush() async {
    try {
      await _apiClient.client.post('/notifications/test-push');
    } catch (e) {
      throw Exception('Failed to trigger test push: $e');
    }
  }

  /// Get all notifications
  Future<List<NotificationModel>> getNotifications({
    int limit = 50,
    int offset = 0,
    bool unreadOnly = false,
  }) async {
    try {
      final response = await _apiClient.client.get(
        '/notifications/',
        queryParameters: {
          'limit': limit,
          'offset': offset,
          'unread_only': unreadOnly,
        },
      );
      return (response.data as List)
          .map((json) => NotificationModel.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to get notifications: $e');
    }
  }

  /// Get unread notification count
  Future<int> getUnreadCount() async {
    try {
      final response = await _apiClient.client.get('/notifications/unread-count');
      return response.data['unread_count'];
    } catch (e) {
      throw Exception('Failed to get unread count: $e');
    }
  }

  /// Mark notification as read
  Future<NotificationModel> markAsRead(int notificationId) async {
    try {
      final response = await _apiClient.client.patch(
        '/notifications/$notificationId/read',
      );
      return NotificationModel.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to mark notification as read: $e');
    }
  }

  /// Mark all notifications as read
  Future<void> markAllAsRead() async {
    try {
      await _apiClient.client.post('/notifications/mark-all-read');
    } catch (e) {
      throw Exception('Failed to mark all as read: $e');
    }
  }

  /// Delete notification
  Future<void> deleteNotification(int notificationId) async {
    try {
      await _apiClient.client.delete('/notifications/$notificationId');
    } catch (e) {
      throw Exception('Failed to delete notification: $e');
    }
  }

  /// Clear all notifications
  Future<void> clearAll() async {
    try {
      await _apiClient.client.delete('/notifications/clear-all');
    } catch (e) {
      throw Exception('Failed to clear notifications: $e');
    }
  }
}
