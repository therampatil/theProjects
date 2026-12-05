enum ParqNotificationType {
  booking,
  gateAlert,
  promo,
  general,
}

class ParqNotification {
  final String id;
  final String title;
  final String message;
  final DateTime timestamp;
  final ParqNotificationType type;
  final bool isRead;
  final String? bookingId;
  final String? actionRoute;

  const ParqNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.timestamp,
    this.type = ParqNotificationType.general,
    this.isRead = false,
    this.bookingId,
    this.actionRoute,
  });

  ParqNotification copyWith({
    String? id,
    String? title,
    String? message,
    DateTime? timestamp,
    ParqNotificationType? type,
    bool? isRead,
    String? bookingId,
    String? actionRoute,
  }) {
    return ParqNotification(
      id: id ?? this.id,
      title: title ?? this.title,
      message: message ?? this.message,
      timestamp: timestamp ?? this.timestamp,
      type: type ?? this.type,
      isRead: isRead ?? this.isRead,
      bookingId: bookingId ?? this.bookingId,
      actionRoute: actionRoute ?? this.actionRoute,
    );
  }

  factory ParqNotification.fromJson(Map<String, dynamic> json) {
    return ParqNotification(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      message: json['message'] as String? ?? '',
      timestamp: DateTime.tryParse(json['timestamp'] as String? ?? '') ??
          DateTime.now(),
      type: ParqNotificationType.values.firstWhere(
        (t) => t.name == (json['type'] as String? ?? 'general'),
        orElse: () => ParqNotificationType.general,
      ),
      isRead: json['is_read'] as bool? ?? false,
      bookingId: json['booking_id'] as String?,
      actionRoute: json['action_route'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'message': message,
      'timestamp': timestamp.toIso8601String(),
      'type': type.name,
      'is_read': isRead,
      'booking_id': bookingId,
      'action_route': actionRoute,
    };
  }
}
