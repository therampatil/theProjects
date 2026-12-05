import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/widgets/wavy_bottom_nav_bar.dart';
import '../../domain/models/parq_notification.dart';
import '../controllers/notification_controller.dart';

class NotificationScreen extends ConsumerStatefulWidget {
  const NotificationScreen({super.key});

  @override
  ConsumerState<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends ConsumerState<NotificationScreen> {
  final int _currentIndex = 2; // Matches design where home is visually selected

  String _formatTime(DateTime dt) {
    final now = DateTime.now();
    final difference = now.difference(dt);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else {
      return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}';
    }
  }

  IconData _getIconForType(ParqNotificationType type) {
    switch (type) {
      case ParqNotificationType.booking:
        return Icons.local_parking_rounded;
      case ParqNotificationType.gateAlert:
        return Icons.qr_code_scanner_rounded;
      case ParqNotificationType.promo:
        return Icons.local_offer_outlined;
      case ParqNotificationType.general:
        return Icons.notifications_none;
    }
  }

  @override
  Widget build(BuildContext context) {
    final notifState = ref.watch(notificationControllerProvider);
    final notifications = notifState.notifications;
    final unreadCount = notifState.unreadCount;

    return Scaffold(
      extendBody: true,
      backgroundColor: const Color(0xFF161F25),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF212E36),
              Color(0xFF131A1E),
            ],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Stack(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 10),
                  // Header Row with padding
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: _buildHeader(unreadCount),
                  ),
                  const SizedBox(height: 25),

                  // Date Separator with unread pill
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _getSectionTitle(notifications),
                          style: const TextStyle(
                            color: Colors.white38,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 0.5,
                          ),
                        ),
                        if (unreadCount > 0)
                          GestureDetector(
                            onTap: () {
                              ref
                                  .read(notificationControllerProvider.notifier)
                                  .markAllAsRead();
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('All notifications marked as read'),
                                  duration: Duration(seconds: 1),
                                  backgroundColor: Color(0xFF2C3E4A),
                                ),
                              );
                            },
                            child: const Text(
                              'Mark all as read',
                              style: TextStyle(
                                color: Color(0xFF67B7D1),
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Notification Cards List
                  Expanded(
                    child: notifications.isEmpty
                        ? _buildEmptyState()
                        : ListView.separated(
                            physics: const BouncingScrollPhysics(),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 20.0, vertical: 8.0),
                            itemCount: notifications.length + 1, // +1 for bottom padding
                            separatorBuilder: (context, index) =>
                                const SizedBox(height: 12),
                            itemBuilder: (context, index) {
                              if (index == notifications.length) {
                                return const SizedBox(height: 120);
                              }
                              final item = notifications[index];
                              return _buildNotificationCard(item);
                            },
                          ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getSectionTitle(List<ParqNotification> items) {
    if (items.isEmpty) return 'Activity Feed';
    return 'Recent Updates';
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.04),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white.withOpacity(0.08)),
              ),
              child: const Icon(
                Icons.notifications_off_outlined,
                color: Colors.white38,
                size: 48,
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'No Notifications',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'You have no unread updates or reservation alerts right now.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white54,
                fontSize: 13,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(int unreadCount) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white, size: 26),
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/home'),
        ),
        const Text(
          'Notifications',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w500,
          ),
        ),
        Row(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(Icons.notifications_none,
                    color: Colors.white70, size: 26),
                if (unreadCount > 0)
                  Positioned(
                    right: -2,
                    top: -2,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: const BoxDecoration(
                        color: Color(0xFF212E36), // Outline mask
                        shape: BoxShape.circle,
                      ),
                      child: Container(
                        height: 16,
                        width: 16,
                        decoration: BoxDecoration(
                          color: const Color(0xFF00E5FF),
                          shape: BoxShape.circle,
                          border: Border.all(
                              color: const Color(0xFF2C3943), width: 1.5),
                        ),
                        child: Center(
                          child: Text(
                            '$unreadCount',
                            style: const TextStyle(
                              color: Colors.black,
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 4),
            PopupMenuButton<String>(
              icon: const Icon(Icons.tune, color: Colors.white70, size: 24),
          color: const Color(0xFF212E36),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: Colors.white.withOpacity(0.1)),
          ),
          onSelected: (val) {
            if (val == 'read_all') {
              ref.read(notificationControllerProvider.notifier).markAllAsRead();
            } else if (val == 'clear_all') {
              ref.read(notificationControllerProvider.notifier).clearAll();
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'read_all',
              child: Row(
                children: [
                  Icon(Icons.done_all, color: Colors.white70, size: 18),
                  SizedBox(width: 10),
                  Text('Mark all as read',
                      style: TextStyle(color: Colors.white, fontSize: 13)),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'clear_all',
              child: Row(
                children: [
                  Icon(Icons.delete_sweep_outlined,
                      color: Colors.redAccent, size: 18),
                  SizedBox(width: 10),
                  Text('Clear all',
                      style: TextStyle(color: Colors.redAccent, fontSize: 13)),
                ],
              ),
            ),
          ],
        ),
      ],
    ),
  ],
);
}

  Widget _buildNotificationCard(ParqNotification item) {
    return InkWell(
      onTap: () {
        ref
            .read(notificationControllerProvider.notifier)
            .markAsRead(item.id);
        if (item.actionRoute != null && item.actionRoute!.isNotEmpty) {
          context.push(item.actionRoute!);
        }
      },
      borderRadius: BorderRadius.circular(22),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: item.isRead
                ? [
                    const Color(0xFF28353D).withOpacity(0.8),
                    const Color(0xFF1B242A).withOpacity(0.8),
                  ]
                : [
                    const Color(0xFF384955),
                    const Color(0xFF233038),
                  ],
          ),
          border: Border.all(
            color: item.isRead
                ? Colors.white.withOpacity(0.03)
                : const Color(0xFF67B7D1).withOpacity(0.3),
            width: item.isRead ? 1.0 : 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(item.isRead ? 0.1 : 0.25),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Glass icon container
            Container(
              height: 48,
              width: 48,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: item.isRead
                      ? [
                          const Color(0xFF434F57),
                          const Color(0xFF313D45),
                        ]
                      : [
                          const Color(0xFF63717B),
                          const Color(0xFF455562),
                        ],
                ),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.white.withOpacity(0.1)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.15),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Icon(
                _getIconForType(item.type),
                color: item.isRead ? Colors.white70 : Colors.white,
                size: 24,
              ),
            ),
            const SizedBox(width: 15),

            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          item.title,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: item.isRead
                                ? FontWeight.w600
                                : FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _formatTime(item.timestamp),
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.4),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    item.message,
                    style: TextStyle(
                      color: Colors.white.withOpacity(item.isRead ? 0.45 : 0.7),
                      fontSize: 12,
                      height: 1.4,
                    ),
                  ),
                  if (item.actionRoute != null) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Text(
                          'View Details',
                          style: TextStyle(
                            color: const Color(0xFF67B7D1).withOpacity(0.9),
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.arrow_forward_ios_rounded,
                          color: Color(0xFF67B7D1),
                          size: 10,
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(width: 10),

            // Delete Icon
            IconButton(
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              icon: const Icon(
                Icons.delete_outline,
                color: Colors.white38,
                size: 18,
              ),
              onPressed: () {
                ref
                    .read(notificationControllerProvider.notifier)
                    .deleteNotification(item.id);
              },
            ),
          ],
        ),
      ),
    );
  }
}
