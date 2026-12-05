import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/providers/shell_tab_provider.dart';
import '../core/providers/followed_stories_provider.dart';
import '../core/theme/nez_colors.dart';
import '../shared/widgets/nez_bottom_nav.dart';
import '../core/services/fcm_service.dart';
import 'feed/presentation/new_home_screen.dart';
import 'explore/presentation/explore_screen.dart';
import 'insights/presentation/insights_screen.dart';
import 'daily/presentation/nez_daily_screen.dart';
import 'profile/presentation/profile_screen.dart';

/// Main shell — hosts bottom nav + page body.
/// Bottom nav: 0=Home, 1=Explore, 2=Nez Daily, 3=Followed News, 4=Insights, 5=Profile
class MainShell extends ConsumerStatefulWidget {
  const MainShell({super.key});

  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell> with WidgetsBindingObserver {
  int _bottomIndex = 0;
  final Set<int> _activatedTabs = {0};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      FCMService.checkPendingNavigation();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Intentionally do not nuke active caches on simple resume to keep screen loading instant.
    // Users can use pull-to-refresh to fetch new content on demand.
  }

  static const _pages = <Widget>[
    NewHomeScreen(),      // 0 – Home
    ExploreScreen(),      // 1 – Explore
    NezDailyScreen(),     // 2 – Nez Daily
    InsightsScreen(),     // 3 - Insights
    ProfileScreen(),      // 4 – Profile
  ];

  void _onBottomTap(int index) {
    setState(() {
      _bottomIndex = index;
      _activatedTabs.add(index);
    });
    ref.read(shellTabProvider.notifier).state = index;
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<int>(shellTabProvider, (_, newIndex) {
      if (newIndex != _bottomIndex) {
        setState(() {
          _bottomIndex = newIndex;
          _activatedTabs.add(newIndex);
        });
      }
    });

    final followedUnreadCount = ref.watch(followedNewsUnreadCountProvider);

    return Scaffold(
      backgroundColor: context.colors.canvas,
      body: IndexedStack(
        index: _bottomIndex,
        children: List.generate(_pages.length, (index) {
          if (_activatedTabs.contains(index)) {
            return _pages[index];
          }
          return const SizedBox.shrink();
        }),
      ),
      bottomNavigationBar: NezBottomNav(
        currentIndex: _bottomIndex,
        onTap: _onBottomTap,
        followedNewsUnreadCount: followedUnreadCount,
      ),
    );
  }
}
