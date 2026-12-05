import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'wavy_bottom_nav_bar.dart';

class MainLayout extends StatefulWidget {
  final Widget child;
  
  const MainLayout({super.key, required this.child});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  int _calculateSelectedIndex(BuildContext context) {
    final String location = GoRouterState.of(context).uri.toString();
    if (location.startsWith('/map')) return 1;
    if (location.startsWith('/saved-parking')) return 2;
    if (location.startsWith('/profile')) return 3;
    if (location.startsWith('/home')) return 0;
    return 0; // Default to home
  }

  void _onItemTapped(int index, BuildContext context) {
    switch (index) {
      case 0:
        context.go('/home');
        break;
      case 1:
        context.go('/map');
        break;
      case 2:
        context.go('/saved-parking');
        break;
      case 3:
        context.go('/profile');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentIndex = _calculateSelectedIndex(context);

    return Scaffold(
      extendBody: true,
      backgroundColor: const Color(0xFF161F25),
      body: Stack(
        children: [
          // The current active screen
          widget.child,
          
          // Persistent Bottom Navigation Bar
          WavyBottomNavBar(
            currentIndex: currentIndex,
            onTap: (index) => _onItemTapped(index, context),
          ),
        ],
      ),
    );
  }
}
