import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/widgets/wavy_bottom_nav_bar.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../widgets/profile_content.dart';
import '../widgets/about_us_content.dart';
import '../widgets/support_content.dart';
import '../widgets/settings_content.dart';
import '../widgets/feedback_content.dart';
import '../widgets/help_content.dart';

class ProfileLayoutScreen extends ConsumerStatefulWidget {
  const ProfileLayoutScreen({super.key});

  @override
  ConsumerState<ProfileLayoutScreen> createState() =>
      _ProfileLayoutScreenState();
}

class _ProfileLayoutScreenState extends ConsumerState<ProfileLayoutScreen> {
  int _currentIndex = 4; // Bottom nav index
  int _selectedTab = 0; // Left pill tab index

  final List<IconData> _navIcons = [
    Icons.person_outline,
    Icons.info_outline,
    Icons.headset_mic_outlined,
    Icons.settings_outlined,
    Icons.rate_review_outlined,
    Icons.help_outline,
    Icons.exit_to_app,
  ];

  Future<void> _handleLogout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF212C33),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Log Out',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: const Text(
          'Are you sure you want to sign out from your ParQ Driver account?',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel', style: TextStyle(color: Colors.white54)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent.shade700,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'Sign Out',
              style:
                  TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await ref.read(authControllerProvider.notifier).logout();
      if (mounted) {
        context.go('/login');
      }
    }
  }

  String _getHeaderTitle() {
    if (_selectedTab == 3) {
      return 'Preferences & Settings';
    }
    switch (_selectedTab) {
      case 0:
        return 'Driver Profile';
      case 1:
        return 'About ParQ';
      case 2:
        return 'Driver Support';
      case 4:
        return 'Feedback';
      case 5:
        return 'Help Center';
      default:
        return 'Profile';
    }
  }

  @override
  Widget build(BuildContext context) {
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
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white, size: 28),
                      onPressed: () {
                        if (context.canPop()) {
                          context.pop();
                        } else {
                          context.go('/home');
                        }
                      },
                    ),
                    const SizedBox(width: 5),
                    Text(
                      _getHeaderTitle(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              // Main Body Layout
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 8, bottom: 110),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Left Floating Pill Nav
                      Padding(
                        padding: const EdgeInsets.only(left: 15.0),
                      child: Container(
                        width: 55,
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1B2329),
                          borderRadius: BorderRadius.circular(30),
                          border:
                              Border.all(color: Colors.white.withOpacity(0.05)),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.3),
                              blurRadius: 10,
                              offset: const Offset(5, 5),
                            )
                          ],
                        ),
                        child: Stack(
                          children: [
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children:
                                  List.generate(_navIcons.length, (index) {
                                bool isActive = _selectedTab == index;
                                return GestureDetector(
                                  onTap: () {
                                    if (index == 6) {
                                      _handleLogout();
                                      return;
                                    }
                                    setState(() {
                                      _selectedTab = index;
                                    });
                                  },
                                  child: Container(
                                    height: 45,
                                    margin:
                                        const EdgeInsets.symmetric(vertical: 5),
                                    child: Center(
                                      child: Icon(
                                        _navIcons[index],
                                        color: isActive
                                            ? const Color(0xFF00E5FF)
                                            : Colors.white54,
                                        size: 22,
                                      ),
                                    ),
                                  ),
                                );
                              }),
                            ),
                            // Sliding Active Indicator
                            AnimatedPositioned(
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeInOut,
                              top: (_selectedTab * 55.0) + 12.5,
                              right: 0,
                              child: Container(
                                width: 4,
                                height: 20,
                                decoration: const BoxDecoration(
                                  color: Color(0xFF00E5FF),
                                  borderRadius: BorderRadius.only(
                                    topLeft: Radius.circular(4),
                                    bottomLeft: Radius.circular(4),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(width: 15),

                    // Right Main Body Content
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(right: 15.0),
                        child: Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFF233038).withOpacity(0.5),
                            borderRadius: BorderRadius.circular(35),
                            border: Border.all(
                                color: Colors.white.withOpacity(0.04)),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.2),
                                blurRadius: 15,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(35),
                            child: Stack(
                              children: [
                                // Background pattern
                                Positioned.fill(
                                  child: Opacity(
                                    opacity: 0.05,
                                    child: CustomPaint(
                                      painter: DiamondPatternPainter(),
                                    ),
                                  ),
                                ),
                                _buildContent(),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        ),
      ),
    );
  }

  Widget _buildContent() {
    switch (_selectedTab) {
      case 0:
        return ProfileContent(
          onNavigateToSettings: () => setState(() => _selectedTab = 3),
        );
      case 1:
        return const AboutUsContent();
      case 2:
        return const SupportContent();
      case 3:
        return const SettingsContent();
      case 4:
        return const FeedbackContent();
      case 5:
        return const HelpContent();
      default:
        return const ProfileContent();
    }
  }
}

class DiamondPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    const spacing = 40.0;
    for (double i = -size.height; i < size.width + size.height; i += spacing) {
      canvas.drawLine(Offset(i, 0), Offset(i + size.height, size.height), paint);
      canvas.drawLine(Offset(i, size.height), Offset(i + size.height, 0), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
