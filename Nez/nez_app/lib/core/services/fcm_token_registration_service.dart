import 'package:flutter/foundation.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import '../../../core/services/fcm_service.dart';
import '../../features/notifications/data/notification_api_client.dart';

class FCMTokenRegistrationService {
  final NotificationApiClient _notificationApiClient;

  FCMTokenRegistrationService(this._notificationApiClient);

  /// Register current FCM token with backend after successful authentication
  Future<void> registerTokenIfAvailable() async {
    try {
      String? token = FCMService.token;
      token ??= await FirebaseMessaging.instance.getToken();
      if (token == null) {
        debugPrint('[FCMRegistration] No FCM token available to register');
        return;
      }

      await _notificationApiClient.registerFCMToken(token);
      debugPrint('[FCMRegistration] Successfully registered FCM token with backend');
    } catch (e) {
      debugPrint('[FCMRegistration] Failed to register FCM token: $e');
      // Don't throw - token registration failure shouldn't block login
    }
  }

  /// Delete FCM token from backend before logout
  Future<void> unregisterToken() async {
    try {
      final token = FCMService.token;
      if (token == null) {
        debugPrint('No FCM token to unregister');
        return;
      }

      await _notificationApiClient.deleteFCMToken(token);
      await FCMService.deleteToken();
      debugPrint('Successfully unregistered FCM token');
    } catch (e) {
      debugPrint('Failed to unregister FCM token: $e');
      // Don't throw - still proceed with logout
    }
  }
}
