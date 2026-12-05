import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/nez_colors.dart';
import '../../../core/theme/nez_typography.dart';
import '../../../shared/widgets/nez_ui.dart';
import '../../../shared/services/api_client.dart';
import '../../auth/data/auth_provider.dart';
import '../../../core/theme/theme_provider.dart';
import '../../notifications/presentation/widgets/notification_settings_sheet.dart';

class SettingScreen extends ConsumerStatefulWidget {
  const SettingScreen({super.key});

  @override
  ConsumerState<SettingScreen> createState() => _SettingScreenState();
}

class _SettingScreenState extends ConsumerState<SettingScreen> {

  // ── Change Email dialog ──
  void _showChangeEmail() {
    final emailCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();
    final passCtrl = TextEditingController();
    String? errorMsg;

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => _NezDialog(
          title: 'Change Email',
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              NezBoldInput(
                label: 'New Email',
                hint: 'new@email.com',
                controller: emailCtrl,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
              ),
              SizedBox(height: 14),
              NezBoldInput(
                label: 'Confirm Email',
                hint: 'Confirm new email',
                controller: confirmCtrl,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
              ),
              SizedBox(height: 14),
              NezBoldInput(
                label: 'Current Password',
                hint: '••••••••',
                controller: passCtrl,
                obscureText: true,
                textInputAction: TextInputAction.done,
              ),
              if (errorMsg != null) ...[
                SizedBox(height: 12),
                NezErrorBlock(message: errorMsg!),
              ],
              SizedBox(height: 20),
              NezPrimaryButton(
                label: 'Update Email',
                onPressed: () async {
                  if (emailCtrl.text.trim().isEmpty ||
                      confirmCtrl.text.trim().isEmpty ||
                      passCtrl.text.isEmpty) {
                    setDialogState(
                        () => errorMsg = 'All fields are required.');
                    return;
                  }
                  if (emailCtrl.text.trim() != confirmCtrl.text.trim()) {
                    setDialogState(
                        () => errorMsg = 'Emails do not match.');
                    return;
                  }
                  final dio = ref.read(apiClientProvider).client;
                  final err = await ref
                      .read(authProvider.notifier)
                      .changeEmail(
                          dio, emailCtrl.text.trim(), passCtrl.text);
                  if (err != null) {
                    setDialogState(() => errorMsg = err);
                  } else {
                    if (!ctx.mounted) return;
                    Navigator.of(ctx).pop();
                    _showConfirmSnack('Email updated successfully.');
                  }
                },
              ),
              SizedBox(height: 10),
              NezOutlineButton(
                label: 'Cancel',
                onPressed: () => Navigator.of(ctx).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Change Password dialog ──
  void _showChangePassword() {
    final currentCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();
    String? errorMsg;

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => _NezDialog(
          title: 'Change Password',
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              NezBoldInput(
                label: 'Current Password',
                hint: '••••••••',
                controller: currentCtrl,
                obscureText: true,
                textInputAction: TextInputAction.next,
              ),
              SizedBox(height: 14),
              NezBoldInput(
                label: 'New Password',
                hint: 'Min 6 characters',
                controller: newCtrl,
                obscureText: true,
                textInputAction: TextInputAction.next,
              ),
              SizedBox(height: 14),
              NezBoldInput(
                label: 'Confirm Password',
                hint: 'Repeat new password',
                controller: confirmCtrl,
                obscureText: true,
                textInputAction: TextInputAction.done,
              ),
              if (errorMsg != null) ...[
                SizedBox(height: 12),
                NezErrorBlock(message: errorMsg!),
              ],
              SizedBox(height: 20),
              NezPrimaryButton(
                label: 'Update Password',
                onPressed: () async {
                  if (newCtrl.text != confirmCtrl.text) {
                    setDialogState(
                        () => errorMsg = 'Passwords do not match.');
                    return;
                  }
                  if (newCtrl.text.length < 6) {
                    setDialogState(() => errorMsg =
                        'Password must be at least 6 characters.');
                    return;
                  }
                  final dio = ref.read(apiClientProvider).client;
                  final err = await ref
                      .read(authProvider.notifier)
                      .changePassword(
                          dio, currentCtrl.text, newCtrl.text);
                  if (err != null) {
                    setDialogState(() => errorMsg = err);
                  } else {
                    if (!ctx.mounted) return;
                    Navigator.of(ctx).pop();
                    _showConfirmSnack('Password updated successfully.');
                  }
                },
              ),
              SizedBox(height: 10),
              NezOutlineButton(
                label: 'Cancel',
                onPressed: () => Navigator.of(ctx).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Manage Notifications sheet ──
  void _showManageNotifications() {
    showNotificationSettingsSheet(context);
  }

  // ── Delete Account dialog ──
  void _showDeleteAccount() {
    String? errorMsg;
    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => _NezDialog(
          title: 'Delete Account',
          isDestructive: true,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'This action is permanent and cannot be undone. All your data, '
                'bookmarks, and preferences will be erased.',
                style: NezTextStyle.subtitle(fontSize: 14),
              ),
              if (errorMsg != null) ...[
                SizedBox(height: 12),
                NezErrorBlock(message: errorMsg!),
              ],
              SizedBox(height: 24),
              GestureDetector(
                onTap: () async {
                  final dio = ref.read(apiClientProvider).client;
                  final err = await ref
                      .read(authProvider.notifier)
                      .deleteAccount(dio);
                  if (err != null) {
                    setDialogState(() => errorMsg = err);
                  } else {
                    if (!ctx.mounted) return;
                    Navigator.of(ctx).pop();
                  }
                },
                child: Container(
                  width: double.infinity,
                  height: 56,
                  decoration: BoxDecoration(
                    color: context.colors.coralDark,
                    borderRadius: BorderRadius.circular(40),
                    border: Border.all(
                        color: context.colors.strokeInk, width: 1.5),
                  ),
                  alignment: Alignment.center,
                  child: Text('Yes, Delete My Account',
                      style: NezTextStyle.button()),
                ),
              ),
              SizedBox(height: 10),
              NezOutlineButton(
                label: 'Cancel',
                onPressed: () => Navigator.of(ctx).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Privacy Policy ──
  void _showPrivacyPolicy() {
    showDialog<void>(
      context: context,
      builder: (ctx) => _NezDialog(
        title: 'Privacy Policy',
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "Your data is processed in accordance with Nez's Privacy Policy. "
              "We do not sell your personal data to third parties. "
              "For full details, visit nez.app/privacy.",
              style: NezTextStyle.subtitle(fontSize: 14),
            ),
            SizedBox(height: 24),
            NezOutlineButton(
              label: 'Close',
              onPressed: () => Navigator.of(ctx).pop(),
            ),
          ],
        ),
      ),
    );
  }

  // ── Clear Search History ──
  void _clearSearchHistory() {
    showDialog<void>(
      context: context,
      builder: (ctx) => _NezDialog(
        title: 'Clear Search History',
        isDestructive: true,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'This will remove all your recent searches. This action cannot be undone.',
              style: NezTextStyle.subtitle(fontSize: 14),
            ),
            SizedBox(height: 24),
            GestureDetector(
              onTap: () {
                Navigator.of(ctx).pop();
                _showConfirmSnack('Search history cleared.');
              },
              child: Container(
                width: double.infinity,
                height: 56,
                decoration: BoxDecoration(
                  color: context.colors.coralDark,
                  borderRadius: BorderRadius.circular(40),
                  border:
                      Border.all(color: context.colors.strokeInk, width: 1.5),
                ),
                alignment: Alignment.center,
                child: Text('Clear History',
                    style: NezTextStyle.button()),
              ),
            ),
            SizedBox(height: 10),
            NezOutlineButton(
              label: 'Cancel',
              onPressed: () => Navigator.of(ctx).pop(),
            ),
          ],
        ),
      ),
    );
  }

  void _showConfirmSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: NezTextStyle.bodySmall(color: context.colors.canvas)),
        backgroundColor: context.colors.ink,
        behavior: SnackBarBehavior.floating,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
                // ── Page header ──────────────────────────────────────────
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        width: 42,
                        height: 42,
                        margin: EdgeInsets.only(top: 4, right: 16),
                        decoration: BoxDecoration(
                          color: context.colors.card,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: context.colors.strokeLight, width: 1.5),
                        ),
                        child: Icon(Icons.arrow_back_rounded, color: context.colors.ink, size: 20),
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'CONFIGURE',
                            style: NezTextStyle.eyebrow(
                                color: context.colors.muted, fontSize: 10),
                          ),
                          SizedBox(height: 2),
                          Text('Settings',
                              style: NezTextStyle.displayLarge(fontSize: 32)),
                        ],
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 32),

                // ── Appearance ───────────────────────────────────────────
                _SectionLabel(label: 'Appearance'),
                _ThemeToggleTile(),
                SizedBox(height: 24),

                // ── Account Settings ─────────────────────────────────────
                _SectionLabel(label: 'Account Settings'),
                _SettingTile(
                    title: 'Change email', onTap: _showChangeEmail),
                _SettingTile(
                    title: 'Change password',
                    onTap: _showChangePassword),

                SizedBox(height: 24),

                // ── Notifications ────────────────────────────────────────
                _SectionLabel(label: 'Notifications'),
                _SettingTile(
                    title: 'Manage Notifications',
                    onTap: _showManageNotifications),

                SizedBox(height: 24),

                // ── Data & Privacy ───────────────────────────────────────
                _SectionLabel(label: 'Data & Privacy'),
                _SettingTile(
                    title: 'Data & Privacy Policy',
                    onTap: _showPrivacyPolicy),
                _SettingTile(
                    title: 'Search History',
                    onTap: _clearSearchHistory),
                _SettingTile(
                  title: 'Delete Account',
                  onTap: _showDeleteAccount,
                  isDestructive: true,
                ),

                SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Section Label ─────────────────────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 6),
      child: Text(
        label.toUpperCase(),
        style: NezTextStyle.eyebrow(color: context.colors.muted, fontSize: 10),
      ),
    );
  }
}

// ── Setting Tile ───────────────────────────────────────────────────────────────

class _SettingTile extends StatefulWidget {
  const _SettingTile({
    required this.title,
    required this.onTap,
    this.isDestructive = false,
  });

  final String title;
  final VoidCallback onTap;
  final bool isDestructive;

  @override
  State<_SettingTile> createState() => _SettingTileState();
}

class _SettingTileState extends State<_SettingTile> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final labelColor =
        widget.isDestructive ? context.colors.coralDark : context.colors.ink;

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        margin: EdgeInsets.symmetric(vertical: 4),
        padding:
            EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        decoration: BoxDecoration(
          color: _pressed ? context.colors.strokeLight : context.colors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: context.colors.strokeLight, width: 1.5),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                widget.title,
                style: NezTextStyle.body(color: labelColor, fontSize: 15),
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: widget.isDestructive
                  ? context.colors.coralDark
                  : context.colors.muted,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Nez Dialog ─────────────────────────────────────────────────────────────────

class _NezDialog extends StatelessWidget {
  const _NezDialog({
    required this.title,
    required this.child,
    this.isDestructive = false,
  });

  final String title;
  final Widget child;
  final bool isDestructive;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: context.colors.canvas,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      insetPadding:
          EdgeInsets.symmetric(horizontal: 28, vertical: 40),
      child: Padding(
        padding: EdgeInsets.fromLTRB(24, 28, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: NezTextStyle.displayLarge(
                      fontSize: 22,
                      color: isDestructive
                          ? context.colors.coralDark
                          : context.colors.ink,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),
            Container(height: 1, color: context.colors.strokeLight),
            SizedBox(height: 20),
            child,
          ],
        ),
      ),
    );
  }
}

// ── Theme Toggle Tile ────────────────────────────────────────────────────────

class _ThemeToggleTile extends ConsumerWidget {
  const _ThemeToggleTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    return Container(
      margin: EdgeInsets.symmetric(vertical: 4),
      padding: EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      decoration: BoxDecoration(
        color: context.colors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.colors.strokeLight, width: 1.5),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Theme Mode',
            style: NezTextStyle.body(fontSize: 16),
          ),
          Container(
            decoration: BoxDecoration(
              color: context.colors.strokeLight.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(20),
            ),
            padding: EdgeInsets.all(4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _ThemeBtn(
                  mode: ThemeMode.system,
                  current: themeMode,
                  icon: Icons.brightness_auto_rounded,
                  onTap: () => ref.read(themeModeProvider.notifier).setThemeMode(ThemeMode.system),
                ),
                _ThemeBtn(
                  mode: ThemeMode.light,
                  current: themeMode,
                  icon: Icons.wb_sunny_rounded,
                  onTap: () => ref.read(themeModeProvider.notifier).setThemeMode(ThemeMode.light),
                ),
                _ThemeBtn(
                  mode: ThemeMode.dark,
                  current: themeMode,
                  icon: Icons.nights_stay_rounded,
                  onTap: () => ref.read(themeModeProvider.notifier).setThemeMode(ThemeMode.dark),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ThemeBtn extends StatelessWidget {
  const _ThemeBtn({
    required this.mode,
    required this.current,
    required this.icon,
    required this.onTap,
  });

  final ThemeMode mode;
  final ThemeMode current;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isSelected = mode == current;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? context.colors.lavender : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Icon(
          icon,
          size: 18,
          color: isSelected ? Colors.white : context.colors.ink.withValues(alpha: 0.5),
        ),
      ),
    );
  }
}
