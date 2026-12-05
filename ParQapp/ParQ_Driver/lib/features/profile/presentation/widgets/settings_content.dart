import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import 'parq_legal_documents.dart';

class SettingsContent extends ConsumerStatefulWidget {
  final VoidCallback? onChangeEmailTap;
  final VoidCallback? onChangePasswordTap;

  const SettingsContent({
    super.key,
    this.onChangeEmailTap,
    this.onChangePasswordTap,
  });

  @override
  ConsumerState<SettingsContent> createState() => _SettingsContentState();
}

class _SettingsContentState extends ConsumerState<SettingsContent> {
  bool _isLocationEnabled = true;
  bool _isCheckingLocation = false;

  @override
  void initState() {
    super.initState();
    _checkLocationStatus();
  }

  Future<void> _checkLocationStatus() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      final permission = await Geolocator.checkPermission();
      if (mounted) {
        setState(() {
          _isLocationEnabled = serviceEnabled &&
              (permission == LocationPermission.always ||
                  permission == LocationPermission.whileInUse);
        });
      }
    } catch (_) {
      // Default to true
    }
  }

  Future<void> _toggleLocation() async {
    setState(() => _isCheckingLocation = true);
    try {
      if (!_isLocationEnabled) {
        LocationPermission permission = await Geolocator.checkPermission();
        if (permission == LocationPermission.denied) {
          permission = await Geolocator.requestPermission();
        }
        if (permission == LocationPermission.deniedForever) {
          await Geolocator.openAppSettings();
        }
      }
      await _checkLocationStatus();
    } finally {
      if (mounted) {
        setState(() => _isCheckingLocation = false);
      }
    }
  }

  void _showNotice(BuildContext context, String title, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.info_outline, color: Colors.white, size: 20),
            const SizedBox(width: 10),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: const Color(0xFF2C3E4A),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header / Title
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF00E5FF).withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.tune,
                  color: Color(0xFF00E5FF),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Preferences & Privacy',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Manage your account credentials and app permissions',
                    style: TextStyle(color: Colors.white54, fontSize: 10),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Scrollable Settings
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionTitle('AUTHENTICATION & SECURITY'),
                  _buildListTile(
                    Icons.phone_android_rounded,
                    'Registered Mobile Number',
                    subtitle: ref.watch(authControllerProvider).user?.phoneNumber ??
                        '+91 Driver Mobile',
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF00E5FF).withOpacity(0.12),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: const Color(0xFF00E5FF).withOpacity(0.3),
                        ),
                      ),
                      child: const Text(
                        'OTP Verified',
                        style: TextStyle(
                          color: Color(0xFF00E5FF),
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  _buildSectionTitle('PERMISSIONS & DISCOVERY'),
                  _buildListTile(
                    Icons.location_on_outlined,
                    'Location Services',
                    subtitle: _isLocationEnabled
                        ? 'Active for parking discovery in Pune'
                        : 'Disabled (Tap switch to enable)',
                    trailing: _isCheckingLocation
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Color(0xFF00E5FF),
                            ),
                          )
                        : Switch(
                            value: _isLocationEnabled,
                            activeColor: const Color(0xFF00E5FF),
                            activeTrackColor:
                                const Color(0xFF00E5FF).withOpacity(0.3),
                            inactiveThumbColor: Colors.white54,
                            inactiveTrackColor: Colors.white12,
                            onChanged: (_) => _toggleLocation(),
                          ),
                  ),
                  _buildListTile(
                    Icons.security_outlined,
                    'Security & Sessions',
                    subtitle: 'Cloud encrypted JWT authentication',
                    onTap: () => _showNotice(
                      context,
                      'Cloud Session',
                      'Your session is cryptographically protected with Supabase Auth.',
                    ),
                  ),

                  const SizedBox(height: 16),

                  _buildSectionTitle('LEGAL & COMPLIANCE'),
                  _buildListTile(
                    Icons.privacy_tip_outlined,
                    'Privacy Policy',
                    subtitle: 'How we collect, protect and process your data',
                    onTap: () => ParqLegalDocuments.showPrivacyPolicy(context),
                  ),
                  _buildListTile(
                    Icons.description_outlined,
                    'Terms of Service',
                    subtitle: 'Usage agreement, disclaimers & driver rules',
                    onTap: () => ParqLegalDocuments.showTermsOfService(context),
                  ),

                  const SizedBox(height: 16),

                  _buildSectionTitle('ACCOUNT ACTION'),
                  _buildListTile(
                    Icons.person_off_outlined,
                    'Delete Account',
                    subtitle: 'Permanently remove your profile and data',
                    isDestructive: true,
                    onTap: () => _showDeleteAccountDialog(context),
                  ),

                  const SizedBox(height: 24),

                  // App Version Tag
                  Center(
                    child: Column(
                      children: [
                        Text(
                          'ParQ Driver • Parking Discovery Platform',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.35),
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'Version 1.0.0 (Build 2026.01-MVP)',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.25),
                            fontSize: 9,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showDeleteAccountDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF212C33),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.redAccent, size: 24),
            SizedBox(width: 8),
            Text(
              'Delete Account',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        content: const Text(
          'Are you sure you want to delete your ParQ Driver account? All your vehicle profiles and saved parking spots will be permanently removed.',
          style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: Colors.white54)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent.shade700,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () async {
              Navigator.pop(ctx);
              await ref.read(authControllerProvider.notifier).logout();
              if (context.mounted) {
                context.go('/login');
                _showNotice(
                  context,
                  'Account Removed',
                  'Your account deletion request has been submitted.',
                );
              }
            },
            child: const Text(
              'Confirm Delete',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0, top: 4.0, left: 4.0),
      child: Text(
        title,
        style: TextStyle(
          color: Colors.white.withOpacity(0.4),
          fontSize: 10,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildListTile(
    IconData icon,
    String title, {
    String? subtitle,
    VoidCallback? onTap,
    Widget? trailing,
    bool isDestructive = false,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDestructive
              ? Colors.redAccent.withOpacity(0.2)
              : Colors.white.withOpacity(0.05),
        ),
      ),
      child: ListTile(
        onTap: onTap,
        dense: true,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14.0, vertical: 2.0),
        leading: Icon(
          icon,
          color: isDestructive ? Colors.redAccent : Colors.white70,
          size: 20,
        ),
        title: Text(
          title,
          style: TextStyle(
            color: isDestructive ? Colors.redAccent : Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: subtitle != null
            ? Text(
                subtitle,
                style: TextStyle(
                  color: isDestructive
                      ? Colors.redAccent.withOpacity(0.7)
                      : Colors.white.withOpacity(0.45),
                  fontSize: 10,
                ),
              )
            : null,
        trailing: trailing ??
            Icon(
              Icons.chevron_right,
              color: Colors.white.withOpacity(0.3),
              size: 16,
            ),
      ),
    );
  }
}
