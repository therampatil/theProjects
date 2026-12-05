import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/nez_colors.dart';
import '../../../../core/theme/nez_typography.dart';
import '../../../settings/data/settings_provider.dart';

/// Shows the Notification Preferences bottom sheet.
Future<void> showNotificationSettingsSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: context.colors.canvas,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => const NotificationSettingsSheet(),
  );
}

/// Notification Settings Sheet — lets the user toggle alert categories.
class NotificationSettingsSheet extends ConsumerStatefulWidget {
  const NotificationSettingsSheet({super.key});

  @override
  ConsumerState<NotificationSettingsSheet> createState() =>
      _NotificationSettingsSheetState();
}

class _NotificationSettingsSheetState
    extends ConsumerState<NotificationSettingsSheet> {
  @override
  Widget build(BuildContext context) {
    final notifAsync = ref.watch(notifPrefsProvider);

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          24,
          24,
          24,
          MediaQuery.of(context).viewInsets.bottom + 32,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Drag handle
            Center(
              child: Container(
                width: 36,
                height: 4,
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: context.colors.strokeLight,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Notification Settings',
                        style: NezTextStyle.displayLarge(fontSize: 22),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Choose which alerts you want to receive.',
                        style: NezTextStyle.subtitle(fontSize: 13),
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: context.colors.card,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: context.colors.strokeLight,
                        width: 1.5,
                      ),
                    ),
                    child: Center(
                      child: Icon(
                        Icons.close_rounded,
                        size: 16,
                        color: context.colors.muted,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // ── Breaking News (always on) ──────────────────────────────
            _NotifToggleTile(
              label: 'Breaking News',
              subtitle: 'Critical breaking news and real-time alerts',
              value: true,
              icon: Icons.campaign_rounded,
              accentColor: context.colors.coral,
              onChanged: (v) {}, // Always on
            ),
            Container(height: 1, color: context.colors.strokeLight),

            // ── Preference toggles from backend ────────────────────────
            notifAsync.when(
              loading: () => Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: CircularProgressIndicator(color: context.colors.coral),
                ),
              ),
              error: (err, _) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Text(
                  'Failed to load preferences',
                  style: NezTextStyle.subtitle(fontSize: 13),
                ),
              ),
              data: (prefs) => Column(
                children: [
                  _NotifToggleTile(
                    label: 'Morning Briefing',
                    subtitle: 'Daily 12 news summary at 6:00 AM',
                    value: prefs.morning,
                    icon: Icons.wb_sunny_rounded,
                    accentColor: context.colors.lavender,
                    onChanged: (v) => ref
                        .read(notifPrefsProvider.notifier)
                        .update(morning: v),
                  ),
                  Container(height: 1, color: context.colors.strokeLight),
                  _NotifToggleTile(
                    label: 'Afternoon Check-in',
                    subtitle: 'Trending stories and market updates at 1:00 PM',
                    value: prefs.afternoon,
                    icon: Icons.trending_up_rounded,
                    accentColor: const Color(0xFF10B981),
                    onChanged: (v) => ref
                        .read(notifPrefsProvider.notifier)
                        .update(afternoon: v),
                  ),
                  Container(height: 1, color: context.colors.strokeLight),
                  _NotifToggleTile(
                    label: 'Streak Reminders',
                    subtitle: 'Keep your daily reading streak alive',
                    value: prefs.streak,
                    icon: Icons.local_fire_department_rounded,
                    accentColor: const Color(0xFFF59E0B),
                    onChanged: (v) => ref
                        .read(notifPrefsProvider.notifier)
                        .update(streak: v),
                  ),
                  Container(height: 1, color: context.colors.strokeLight),
                  _NotifToggleTile(
                    label: 'Weekly Recap',
                    subtitle: 'Sunday summary of top insights from the week',
                    value: prefs.weekly,
                    icon: Icons.auto_awesome_rounded,
                    accentColor: context.colors.lavender,
                    onChanged: (v) => ref
                        .read(notifPrefsProvider.notifier)
                        .update(weekly: v),
                  ),
                  Container(height: 1, color: context.colors.strokeLight),
                  _NotifToggleTile(
                    label: 'Followed Stories',
                    subtitle: 'Updates on stories and topics you follow',
                    value: prefs.followed,
                    icon: Icons.bookmark_added_rounded,
                    accentColor: context.colors.coral,
                    onChanged: (v) => ref
                        .read(notifPrefsProvider.notifier)
                        .update(followed: v),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NotifToggleTile extends StatelessWidget {
  const _NotifToggleTile({
    required this.label,
    required this.subtitle,
    required this.value,
    required this.onChanged,
    this.icon,
    this.accentColor,
  });

  final String label;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  final IconData? icon;
  final Color? accentColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: [
          if (icon != null) ...[
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: (accentColor ?? context.colors.coral).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: (accentColor ?? context.colors.coral).withValues(alpha: 0.25),
                  width: 1,
                ),
              ),
              child: Center(
                child: Icon(
                  icon,
                  size: 18,
                  color: accentColor ?? context.colors.coral,
                ),
              ),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: NezTextStyle.body(fontSize: 15)),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: NezTextStyle.subtitle(fontSize: 12),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            activeThumbColor: context.colors.coral,
            activeTrackColor: context.colors.coral.withValues(alpha: 0.25),
            inactiveThumbColor: context.colors.muted,
            inactiveTrackColor: context.colors.strokeLight,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
