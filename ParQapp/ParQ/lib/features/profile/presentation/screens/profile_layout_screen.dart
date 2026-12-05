import 'dart:math';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/widgets/wavy_bottom_nav_bar.dart';
import '../widgets/profile_content.dart';
import '../widgets/about_us_content.dart';
import '../widgets/support_content.dart';
import '../widgets/settings_content.dart';
import '../widgets/feedback_content.dart';
import '../widgets/help_content.dart';
import '../widgets/change_email_content.dart';
import '../widgets/change_password_content.dart';

enum ProfileSubPage { main, changeEmail, changePassword }

class ProfileLayoutScreen extends StatefulWidget {
  const ProfileLayoutScreen({super.key});

  @override
  State<ProfileLayoutScreen> createState() => _ProfileLayoutScreenState();
}

class _ProfileLayoutScreenState extends State<ProfileLayoutScreen> {
  int _currentIndex = 4; // Bottom nav index
  int _selectedTab = 0; // Left pill tab index
  ProfileSubPage _currentSubPage = ProfileSubPage.main;

  final List<IconData> _navIcons = [
    Icons.person_outline,
    Icons.info_outline,
    Icons.headset_mic_outlined,
    Icons.settings_outlined,
    Icons.rate_review_outlined,
    Icons.help_outline,
    Icons.exit_to_app,
  ];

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
          child: Stack(
            children: [
              // Main Body Layout
              Padding(
                padding: const EdgeInsets.only(top: 20, bottom: 120),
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
                          color: const Color(0xFF1B2329), // Very dark pill
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(color: Colors.white.withOpacity(0.05)),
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
                              children: List.generate(_navIcons.length, (index) {
                                bool isActive = _selectedTab == index;
                                return GestureDetector(
                                  onTap: () {
                                    if (index == 6) {
                                      // Logout
                                      context.go('/login');
                                      return;
                                    }
                                    setState(() {
                                      _selectedTab = index;
                                      _currentSubPage = ProfileSubPage.main;
                                    });
                                  },
                                  child: Container(
                                    height: 45,
                                    margin: const EdgeInsets.symmetric(vertical: 5),
                                    child: Center(
                                      child: Icon(
                                        _navIcons[index],
                                        color: isActive ? Colors.white : Colors.white54,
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
                              top: (_selectedTab * 55.0) + 12.5, // 55 height per item (45 + 10 margin). 12.5 offset to center 20px bar in 45px icon
                              right: 0,
                              child: Container(
                                width: 3,
                                height: 20,
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.only(
                                    topLeft: Radius.circular(3),
                                    bottomLeft: Radius.circular(3),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    
                    // The Stacked Cards Area
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(right: 20, top: 10, bottom: 10),
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 600),
                          layoutBuilder: (Widget? currentChild, List<Widget> previousChildren) {
                            return Stack(
                              alignment: Alignment.centerRight,
                              children: <Widget>[
                                ...previousChildren,
                                if (currentChild != null) currentChild,
                              ],
                            );
                          },
                          transitionBuilder: (Widget child, Animation<double> animation) {
                            // "Stacking it up one up the other" effect
                            // New card comes from back to front, old card fades out.
                            final rotateAnim = Tween(begin: pi, end: 0.0).animate(
                              CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)
                            );
                            
                            return AnimatedBuilder(
                              animation: rotateAnim,
                              child: child,
                              builder: (context, child) {
                                final isUnder = (ValueKey('$_selectedTab-$_currentSubPage') != child?.key);
                                var tilt = ((animation.value - 0.5).abs() - 0.5) * 0.003;
                                tilt *= isUnder ? -1.0 : 1.0;
                                final value = isUnder ? min(rotateAnim.value, pi / 2) : rotateAnim.value;
                                
                                // Add sliding and scaling to enhance the stacking effect
                                final scale = isUnder ? (1.0 + (1.0 - animation.value) * 0.1) : (0.8 + animation.value * 0.2);
                                final slide = isUnder ? Offset((1.0 - animation.value) * 100, 0) : Offset.zero;
                                
                                return Transform(
                                  transform: Matrix4.translationValues(slide.dx, slide.dy, 0.0)
                                    ..scale(scale)
                                    ..rotateY(value)
                                    ..setEntry(3, 0, tilt),
                                  alignment: Alignment.center,
                                  child: child,
                                );
                              },
                            );
                          },
                          child: KeyedSubtree(
                            key: ValueKey('$_selectedTab-$_currentSubPage'),
                            child: Stack(
                              alignment: Alignment.centerRight,
                              children: [
                                // 3rd Card (Deepest back)
                                Positioned(
                                  left: 10,
                                  right: 0,
                                  top: 60,
                                  bottom: 60,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF1E262C),
                                      borderRadius: BorderRadius.circular(35),
                                      boxShadow: [
                                        BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 10)
                                      ]
                                    ),
                                  ),
                                ),
                                // 2nd Card (Middle)
                                Positioned(
                                  left: 30,
                                  right: 0,
                                  top: 30,
                                  bottom: 30,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF27343D),
                                      borderRadius: BorderRadius.circular(35),
                                      border: Border.all(color: Colors.white.withOpacity(0.02)),
                                      boxShadow: [
                                        BoxShadow(color: Colors.black.withOpacity(0.25), blurRadius: 10, offset: const Offset(-5, 0))
                                      ]
                                    ),
                                  ),
                                ),
                                // 1st Card (Front Main)
                                Positioned(
                                  left: 55,
                                  right: 0,
                                  top: 0,
                                  bottom: 0,
                                  child: Container(
                                    clipBehavior: Clip.antiAlias,
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                        colors: [
                                          Color(0xFF384955),
                                          Color(0xFF233038),
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(35),
                                      border: Border.all(color: Colors.white.withOpacity(0.08)),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.3),
                                          blurRadius: 15,
                                          offset: const Offset(-8, 5),
                                        ),
                                      ],
                                    ),
                                    child: _buildFrontCardContent(),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              
              // Bottom Nav Bar
               WavyBottomNavBar(
                currentIndex: _currentIndex,
                onTap: (index) {
                  setState(() => _currentIndex = index);
                  if (WavyBottomNavBar.isAuthorityMode) {
                    if (index == 0) context.go('/device-dashboard');
                    if (index == 2) context.go('/authority-home');
                    if (index == 1) context.go('/qr-scan');
                    if (index == 3) context.go('/authority-bookings');
                  } else {
                    if (index == 0) context.go('/saved-parking');
                    if (index == 2) context.go('/home');
                    if (index == 1) context.go('/qr-scan');
                    if (index == 3) context.go('/bookings');
                  }
                  // We are currently on index 4 (Profile)
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFrontCardContent() {
    if (_selectedTab == 3) {
      if (_currentSubPage == ProfileSubPage.changeEmail) {
        return const ChangeEmailContent();
      } else if (_currentSubPage == ProfileSubPage.changePassword) {
        return const ChangePasswordContent();
      }
      return SettingsContent(
        onChangeEmailTap: () => setState(() => _currentSubPage = ProfileSubPage.changeEmail),
        onChangePasswordTap: () => setState(() => _currentSubPage = ProfileSubPage.changePassword),
      );
    }
    
    switch (_selectedTab) {
      case 0:
        return const ProfileContent();
      case 1:
        return const AboutUsContent();
      case 2:
        return const SupportContent();
      case 4:
        return const FeedbackContent();
      case 5:
        return const HelpContent();
      default:
        return const Center(child: Text("Coming Soon", style: TextStyle(color: Colors.white70)));
    }
  }
}
