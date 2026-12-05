import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/nez_colors.dart';
import '../../../core/theme/nez_typography.dart';
import '../../../shared/widgets/nez_page_header.dart';
import '../../../shared/widgets/nez_shimmer.dart';
import '../../auth/data/auth_provider.dart';
import '../../insights/data/insights_provider.dart';
import '../../bookmarks/presentation/bookmarks_screen.dart';
import '../../settings/presentation/setting_screen.dart';
import '../../help/presentation/help_screen.dart';
import '../../about/presentation/about_screen.dart';
import '../../onboarding/data/preferences_provider.dart';
import 'widgets/profile_sections.dart';
import 'widgets/profile_sheets.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final prefsAsync = ref.watch(preferencesProvider);
    final insightsAsync = ref.watch(insightsProvider);

    final displayName = (authState.username?.isNotEmpty == true)
        ? authState.username!
        : (authState.email?.split('@').first ?? 'User');
    final resolvedAvatar = (authState.profilePhoto?.isNotEmpty ?? false)
        ? authState.profilePhoto!
        : 'assets/profile_photos/avatar_01.png';

    return Scaffold(
      backgroundColor: context.colors.canvas,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: BouncingScrollPhysics(),
          padding: EdgeInsets.only(bottom: 48),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 20),

                // ── Page header ────────────────────────────────────────────
                NezPageHeader(
                  eyebrow: 'YOUR',
                  title: 'Profile',
                  trailing: GestureDetector(
                    onTap: () => _showProfileMenu(context, ref),
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: context.colors.card,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                            color: context.colors.strokeLight, width: 1.5),
                      ),
                      child: Icon(
                        Icons.more_vert_rounded,
                        size: 20,
                        color: context.colors.ink,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 28),

                // ── Avatar + Name row ──────────────────────────────────────
                Container(
                  padding: EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: context.colors.card,
                    borderRadius: BorderRadius.circular(20),
                    border:
                        Border.all(color: context.colors.strokeLight, width: 1.5),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      GestureDetector(
                        onTap: () => _showPickAvatar(context, ref),
                        child: Stack(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: Image.asset(
                                resolvedAvatar,
                                width: 60,
                                height: 60,
                                fit: BoxFit.cover,
                              ),
                            ),
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: Container(
                                width: 20,
                                height: 20,
                                decoration: BoxDecoration(
                                  color: context.colors.ink,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                      color: context.colors.canvas, width: 2),
                                ),
                                child: Icon(
                                  Icons.edit_rounded,
                                  size: 11,
                                  color: context.colors.canvas,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        displayName,
                                        style: NezTextStyle.displayLarge(
                                            fontSize: 22),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      if (authState.email != null) ...[
                                        SizedBox(height: 2),
                                        Text(
                                          authState.email!,
                                          style: NezTextStyle.subtitle(fontSize: 14),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                SizedBox(width: 8),
                                GestureDetector(
                                  onTap: () => _showEditUsername(
                                      context, ref, authState.username ?? ''),
                                  child: Container(
                                    width: 32,
                                    height: 32,
                                    decoration: BoxDecoration(
                                      color: context.colors.canvas,
                                      borderRadius:
                                          BorderRadius.circular(10),
                                      border: Border.all(
                                          color: context.colors.strokeLight,
                                          width: 1.5),
                                    ),
                                    child: Center(
                                      child: Image.asset(
                                        'assets/images/edit-text.png',
                                        width: 14,
                                        height: 14,
                                        color: context.colors.muted,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 28),

                // ── Preferences section ────────────────────────────────────
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'YOUR TOPICS',
                          style: NezTextStyle.eyebrow(
                              color: context.colors.muted, fontSize: 10),
                        ),
                        SizedBox(height: 2),
                        Text('Preferences',
                            style: NezTextStyle.displayLarge(fontSize: 22)),
                      ],
                    ),
                    Spacer(),
                    GestureDetector(
                      onTap: () => _showEditPreferences(
                          context, ref, prefsAsync.valueOrNull ?? []),
                      child: Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: context.colors.card,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color: context.colors.strokeLight, width: 1.5),
                        ),
                        child: Center(
                          child: Image.asset(
                            'assets/images/edit-text.png',
                            width: 16,
                            height: 16,
                            color: context.colors.ink,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 14),
                prefsAsync.when(
                  loading: () => NezShimmer(
                    child: Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        NezShimmerBlock(width: 80, height: 36, borderRadius: 20),
                        NezShimmerBlock(width: 120, height: 36, borderRadius: 20),
                        NezShimmerBlock(width: 90, height: 36, borderRadius: 20),
                      ],
                    ),
                  ),
                  error: (_, _) => Text(
                    'Could not load preferences.',
                    style: NezTextStyle.subtitle(),
                  ),
                  data: (categories) => categories.isEmpty
                      ? GestureDetector(
                          onTap: () =>
                              _showEditPreferences(context, ref, []),
                          child: Text(
                            'No preferences set. Tap to add →',
                            style: NezTextStyle.subtitle(),
                          ),
                        )
                      : Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: categories
                              .map((label) =>
                                  ProfilePreferenceChip(label: label))
                              .toList(),
                        ),
                ),

                SizedBox(height: 32),

                // ── Streak section ─────────────────────────────────────────
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'READING HABIT',
                      style: NezTextStyle.eyebrow(
                          color: context.colors.muted, fontSize: 10),
                    ),
                    SizedBox(height: 2),
                    Text('Streak',
                        style: NezTextStyle.displayLarge(fontSize: 22)),
                  ],
                ),
                SizedBox(height: 12),
                insightsAsync.when(
                  loading: () => NezShimmer(
                    child: NezShimmerBlock(
                      width: double.infinity,
                      height: 80,
                      borderRadius: 20,
                    ),
                  ),
                  error: (_, _) => Text(
                    "You're building a consistent reading habit.",
                    style: NezTextStyle.subtitle(fontSize: 14),
                  ),
                  data: (data) => ProfileStreakMiniCard(data: data),
                ),

                SizedBox(height: 32),



                SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Bottom sheet: 3-dot menu ──────────────────────────────────────────────

  void _showProfileMenu(BuildContext context, WidgetRef ref) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.colors.canvas,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (_) => SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.only(bottom: 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Handle
                Padding(
                  padding: EdgeInsets.only(top: 12, bottom: 16),
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: context.colors.muted.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                // Section label
                Padding(
                  padding: EdgeInsets.fromLTRB(24, 0, 24, 12),
                  child: Row(
                    children: [
                      Text('MORE',
                          style: NezTextStyle.eyebrow(
                              color: context.colors.muted, fontSize: 10)),
                    ],
                  ),
                ),
                _MenuTile(
                  icon: Icons.newspaper_rounded,
                  label: 'Following',
                  subtitle: 'Manage your followed news sources',
                  onTap: () {
                    Navigator.pop(context);
                    context.push('/following');
                  },
                ),
                _MenuTile(
                  icon: Icons.bookmark_rounded,
                  label: 'Saved',
                  subtitle: 'Your bookmarked articles',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => BookmarksScreen()));
                  },
                ),
                _MenuTile(
                  assetPath: 'assets/images/setting (1).png',
                  label: 'Settings',
                  subtitle: 'Account & notifications',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => SettingScreen()));
                  },
                ),
                _MenuTile(
                  assetPath: 'assets/images/help-web-button.png',
                  label: 'Help',
                  subtitle: 'FAQs & support',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => HelpScreen()));
                  },
                ),
                _MenuTile(
                  assetPath: 'assets/images/information-button.png',
                  label: 'About',
                  subtitle: 'About Nez',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => AboutScreen()));
                  },
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24),
                  child: Container(height: 1, color: context.colors.strokeLight),
                ),
                _MenuTile(
                  icon: Icons.logout_rounded,
                  label: 'Log Out',
                  subtitle: 'Sign out of your account',
                  isDestructive: true,
                  onTap: () {
                    Navigator.pop(context);
                    ref.read(authProvider.notifier).logout();
                    context.go('/login');
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showEditUsername(BuildContext context, WidgetRef ref, String current) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.colors.canvas,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => EditUsernameSheet(current: current, ref: ref),
    );
  }

  void _showPickAvatar(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.colors.canvas,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => PickAvatarSheet(ref: ref),
    );
  }

  void _showEditPreferences(
      BuildContext context, WidgetRef ref, List<String> current) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.colors.canvas,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => EditPreferencesSheet(current: current, ref: ref),
    );
  }
}

// ── Menu Tile ────────────────────────────────────────────────────────────────

class _MenuTile extends StatelessWidget {
  const _MenuTile({
    required this.label,
    required this.subtitle,
    required this.onTap,
    this.icon,
    this.assetPath,
    this.isDestructive = false,
  });

  final String label;
  final String subtitle;
  final VoidCallback onTap;
  final IconData? icon;
  final String? assetPath;
  final bool isDestructive;

  @override
  Widget build(BuildContext context) {
    final color = isDestructive ? context.colors.coral : context.colors.ink;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24, vertical: 10),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: isDestructive
                    ? context.colors.coral.withValues(alpha: 0.1)
                    : context.colors.card,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isDestructive
                      ? context.colors.coral.withValues(alpha: 0.4)
                      : context.colors.strokeLight,
                  width: 1.5,
                ),
              ),
              child: Center(
                child: assetPath != null
                    ? Image.asset(assetPath!,
                        width: 20, height: 20, color: color)
                    : Icon(icon, size: 20, color: color),
              ),
            ),
            SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: NezTextStyle.body(
                        fontSize: 15,
                        color: isDestructive ? context.colors.coral : context.colors.ink),
                  ),
                  Text(subtitle,
                      style: NezTextStyle.subtitle(fontSize: 12)),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded,
                size: 18, color: context.colors.muted),
          ],
        ),
      ),
    );
  }
}
