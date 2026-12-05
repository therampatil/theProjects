import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/nez_colors.dart';
import '../../feed/data/article_model.dart';
import '../../feed/data/feed_provider.dart';
import '../data/notification_model.dart';
import '../providers/notifications_provider.dart';
import 'widgets/notification_settings_sheet.dart';

enum _NotificationFilter { all, unread, breaking }

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  _NotificationFilter _selectedFilter = _NotificationFilter.all;

  void _handleNotificationTap(NezNotification item) {
    ref.read(notificationsProvider.notifier).markRead(item.id);

    if (item.deepLink != null && item.deepLink!.trim().isNotEmpty) {
      context.push(item.deepLink!);
      return;
    }

    if (item.type == NotificationType.daily12) {
      context.go('/home');
      return;
    }

    // Try finding matching article from cache by title
    final headlines = ref.read(headlinesProvider).valueOrNull ?? [];
    final feed = ref.read(feedProvider).valueOrNull ?? [];
    final all = [...headlines, ...feed];

    final titleLower = item.title.toLowerCase();
    for (final article in all) {
      final aTitle = article.title.toLowerCase();
      if (aTitle.contains(titleLower) || titleLower.contains(aTitle)) {
        context.push('/article/${article.id}');
        return;
      }
    }

    // Fallback: check mock allArticles
    for (int i = 0; i < allArticles.length; i++) {
      if (allArticles[i].headline.toLowerCase().contains(titleLower) ||
          titleLower.contains(allArticles[i].headline.toLowerCase())) {
        context.push('/article/$i');
        return;
      }
    }

    // Default to home feed
    context.go('/home');
  }

  void _confirmClearAll(int count) {
    final colors = context.colors;
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: colors.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: colors.strokeLight, width: 1.2),
        ),
        title: Text(
          'Clear all notifications?',
          style: GoogleFonts.nunito(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: colors.ink,
          ),
        ),
        content: Text(
          'This will remove all $count notifications from your inbox.',
          style: GoogleFonts.nunito(
            fontSize: 14,
            color: colors.muted,
          ),
        ),
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(
              'Cancel',
              style: GoogleFonts.nunito(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: colors.muted,
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              ref.read(notificationsProvider.notifier).clearAll();
            },
            child: Text(
              'Clear',
              style: GoogleFonts.nunito(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: colors.coral,
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<NezNotification> _filterList(List<NezNotification> items) {
    switch (_selectedFilter) {
      case _NotificationFilter.all:
        return items;
      case _NotificationFilter.unread:
        return items.where((n) => !n.isRead).toList();
      case _NotificationFilter.breaking:
        return items
            .where((n) => n.type == NotificationType.breakingNews)
            .toList();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final notifications = ref.watch(notificationsProvider);
    final unread = ref.watch(unreadCountProvider);
    final filtered = _filterList(notifications);

    return Scaffold(
      backgroundColor: colors.canvas,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── Minimalist Header ─────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 10),
              child: Row(
                children: [
                  // Minimal back button
                  GestureDetector(
                    onTap: () => Navigator.of(context).maybePop(),
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: colors.card,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: colors.strokeLight,
                          width: 1.2,
                        ),
                      ),
                      child: Center(
                        child: Icon(
                          Icons.arrow_back_rounded,
                          size: 18,
                          color: colors.ink,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),

                  // Title & Unread indicator
                  Expanded(
                    child: Row(
                      children: [
                        Text(
                          'Notifications',
                          style: GoogleFonts.nunito(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            color: colors.ink,
                          ),
                        ),
                        if (unread > 0) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: colors.coral.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '$unread',
                              style: GoogleFonts.nunito(
                                fontSize: 11,
                                fontWeight: FontWeight.w900,
                                color: colors.coral,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  // Mark all read button
                  if (unread > 0)
                    IconButton(
                      icon: Icon(
                        Icons.done_all_rounded,
                        size: 20,
                        color: colors.muted,
                      ),
                      tooltip: 'Mark all as read',
                      splashRadius: 20,
                      onPressed: () {
                        ref.read(notificationsProvider.notifier).markAllRead();
                      },
                    ),

                  // Menu for Settings & Clear
                  PopupMenuButton<String>(
                    tooltip: 'Options',
                    offset: const Offset(0, 42),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(color: colors.strokeLight),
                    ),
                    color: colors.card,
                    elevation: 4,
                    icon: Icon(
                      Icons.more_horiz_rounded,
                      color: colors.muted,
                      size: 20,
                    ),
                    onSelected: (val) {
                      if (val == 'settings') {
                        showNotificationSettingsSheet(context);
                      } else if (val == 'clear') {
                        _confirmClearAll(notifications.length);
                      }
                    },
                    itemBuilder: (ctx) => [
                      PopupMenuItem(
                        value: 'settings',
                        child: Row(
                          children: [
                            Icon(Icons.tune_rounded, size: 18, color: colors.ink),
                            const SizedBox(width: 10),
                            Text(
                              'Settings',
                              style: GoogleFonts.nunito(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: colors.ink,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (notifications.isNotEmpty)
                        PopupMenuItem(
                          value: 'clear',
                          child: Row(
                            children: [
                              Icon(Icons.clear_all_rounded, size: 18, color: colors.coral),
                              const SizedBox(width: 10),
                              Text(
                                'Clear all',
                                style: GoogleFonts.nunito(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: colors.coral,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),

            // ── Minimalist Segmented Tabs ─────────────────────────────────
            if (notifications.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
                child: Row(
                  children: [
                    _MinimalTab(
                      label: 'All',
                      count: notifications.length,
                      selected: _selectedFilter == _NotificationFilter.all,
                      colors: colors,
                      onTap: () => setState(() => _selectedFilter = _NotificationFilter.all),
                    ),
                    const SizedBox(width: 8),
                    _MinimalTab(
                      label: 'Unread',
                      count: unread,
                      selected: _selectedFilter == _NotificationFilter.unread,
                      colors: colors,
                      onTap: () => setState(() => _selectedFilter = _NotificationFilter.unread),
                    ),
                    const SizedBox(width: 8),
                    _MinimalTab(
                      label: 'Breaking',
                      selected: _selectedFilter == _NotificationFilter.breaking,
                      colors: colors,
                      onTap: () => setState(() => _selectedFilter = _NotificationFilter.breaking),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 6),

            // ── Notification List ─────────────────────────────────────────
            Expanded(
              child: notifications.isEmpty
                  ? _buildEmptyState(colors, 'No notifications yet')
                  : filtered.isEmpty
                      ? _buildEmptyState(
                          colors,
                          _selectedFilter == _NotificationFilter.unread
                              ? 'No unread notifications'
                              : 'No notifications in this filter',
                        )
                      : RefreshIndicator(
                          color: colors.coral,
                          backgroundColor: colors.card,
                          onRefresh: () =>
                              ref.read(notificationsProvider.notifier).refresh(),
                          child: ListView.separated(
                            padding: const EdgeInsets.fromLTRB(18, 6, 18, 28),
                            physics: const AlwaysScrollableScrollPhysics(
                              parent: BouncingScrollPhysics(),
                            ),
                            itemCount: filtered.length,
                            separatorBuilder: (_, _) => const SizedBox(height: 8),
                            itemBuilder: (context, index) {
                              final item = filtered[index];
                              return Dismissible(
                                key: ValueKey(item.id),
                                direction: DismissDirection.endToStart,
                                background: Container(
                                  alignment: Alignment.centerRight,
                                  padding: const EdgeInsets.only(right: 18),
                                  decoration: BoxDecoration(
                                    color: colors.coral.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Icon(
                                    Icons.delete_outline_rounded,
                                    color: colors.coral,
                                    size: 20,
                                  ),
                                ),
                                onDismissed: (_) {
                                  ref
                                      .read(notificationsProvider.notifier)
                                      .delete(item.id);
                                },
                                child: _MinimalNotificationTile(
                                  item: item,
                                  colors: colors,
                                  onTap: () => _handleNotificationTap(item),
                                ),
                              );
                            },
                          ),
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(NezThemeExtension colors, String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: colors.card,
              shape: BoxShape.circle,
              border: Border.all(color: colors.strokeLight, width: 1.2),
            ),
            child: Icon(
              Icons.notifications_none_rounded,
              size: 24,
              color: colors.muted,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'All caught up',
            style: GoogleFonts.nunito(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: colors.ink,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            message,
            style: GoogleFonts.nunito(
              fontSize: 13,
              color: colors.muted,
            ),
          ),
        ],
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
// MINIMAL TAB PILL
// ──────────────────────────────────────────────────────────────────────────────

class _MinimalTab extends StatelessWidget {
  const _MinimalTab({
    required this.label,
    this.count,
    required this.selected,
    required this.colors,
    required this.onTap,
  });

  final String label;
  final int? count;
  final bool selected;
  final NezThemeExtension colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? colors.ink : colors.card,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? colors.ink : colors.strokeLight,
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: GoogleFonts.nunito(
                fontSize: 12,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w700,
                color: selected ? colors.canvas : colors.muted,
              ),
            ),
            if (count != null && count! > 0) ...[
              const SizedBox(width: 5),
              Text(
                '$count',
                style: GoogleFonts.nunito(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: selected
                      ? colors.canvas.withValues(alpha: 0.8)
                      : colors.muted,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
// MINIMAL NOTIFICATION TILE
// ──────────────────────────────────────────────────────────────────────────────

class _MinimalNotificationTile extends StatelessWidget {
  const _MinimalNotificationTile({
    required this.item,
    required this.colors,
    required this.onTap,
  });

  final NezNotification item;
  final NezThemeExtension colors;
  final VoidCallback onTap;

  IconData _getIcon() {
    switch (item.type) {
      case NotificationType.breakingNews:
        return Icons.bolt_rounded;
      case NotificationType.daily12:
        return Icons.auto_awesome_rounded;
      case NotificationType.followedTopic:
        return Icons.star_rounded;
      case NotificationType.weeklyRecap:
        return Icons.pie_chart_rounded;
      case NotificationType.savedStoryUpdate:
        return Icons.update_rounded;
      default:
        return Icons.notifications_none_rounded;
    }
  }

  Color _getIconColor() {
    switch (item.type) {
      case NotificationType.breakingNews:
        return colors.coral;
      case NotificationType.daily12:
        return const Color(0xFF8B5CF6);
      case NotificationType.followedTopic:
        return const Color(0xFFF59E0B);
      case NotificationType.weeklyRecap:
        return const Color(0xFF10B981);
      default:
        return colors.muted;
    }
  }

  String _getTypeLabel() {
    switch (item.type) {
      case NotificationType.breakingNews:
        return 'BREAKING';
      case NotificationType.daily12:
        return 'DAILY 12';
      case NotificationType.followedTopic:
        return 'TOPIC';
      case NotificationType.weeklyRecap:
        return 'RECAP';
      case NotificationType.savedStoryUpdate:
        return 'UPDATE';
      default:
        return 'NEWS';
    }
  }

  @override
  Widget build(BuildContext context) {
    final iconColor = _getIconColor();

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: colors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: item.isRead
                ? colors.strokeLight.withValues(alpha: 0.5)
                : colors.coral.withValues(alpha: 0.35),
            width: 1,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Circular subtle category icon
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Icon(
                  _getIcon(),
                  size: 17,
                  color: iconColor,
                ),
              ),
            ),
            const SizedBox(width: 12),

            // Content column
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Meta row: Type • Time • Unread dot
                  Row(
                    children: [
                      Text(
                        _getTypeLabel(),
                        style: GoogleFonts.nunito(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: iconColor,
                          letterSpacing: 0.6,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        '•',
                        style: TextStyle(fontSize: 10, color: colors.muted),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        item.timeAgo,
                        style: GoogleFonts.nunito(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: colors.muted,
                        ),
                      ),
                      const Spacer(),
                      if (!item.isRead)
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: colors.coral,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 3),

                  // Title
                  Text(
                    item.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.nunito(
                      fontSize: 14,
                      fontWeight:
                          item.isRead ? FontWeight.w600 : FontWeight.w800,
                      color: colors.ink,
                      height: 1.3,
                    ),
                  ),

                  // Body snippet
                  if (item.body.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(
                      item.body,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.nunito(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                        color: colors.muted,
                        height: 1.35,
                      ),
                    ),
                  ],
                ],
              ),
            ),

            // Optional small image thumbnail
            if (item.imageUrl != null && item.imageUrl!.isNotEmpty) ...[
              const SizedBox(width: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  item.imageUrl!,
                  width: 44,
                  height: 44,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const SizedBox(),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
