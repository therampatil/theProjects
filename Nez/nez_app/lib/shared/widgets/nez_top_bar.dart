import 'package:flutter/material.dart';
import '../../core/theme/nez_colors.dart';
import '../../features/notifications/presentation/notifications_screen.dart';
import '../../features/search/presentation/search_screen.dart';

class NezTopBar extends StatelessWidget {
  const NezTopBar({
    this.padding = const EdgeInsets.fromLTRB(24, 20, 24, 16),
    this.showNotificationBadge = false,
    this.showLogo = true,
    super.key,
  });

  final EdgeInsets padding;
  final bool showNotificationBadge;
  final bool showLogo;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (showLogo)
            Image.asset(
              'assets/images/nez_logo.png',
              height: 36,
              fit: BoxFit.contain,
            ),
          const Spacer(),
          GestureDetector(
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const SearchScreen()),
              );
            },
            child: Image.asset(
              'assets/images/search.png',
              width: 24,
              height: 24,
              color: context.colors.ink,
            ),
          ),
          const SizedBox(width: 20),
          GestureDetector(
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const NotificationsScreen(),
                ),
              );
            },
            behavior: HitTestBehavior.opaque,
            child: SizedBox(
              width: 32,
              height: 32,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(
                    child: Center(
                      child: Image.asset(
                        'assets/images/notification.png',
                        width: 24,
                        height: 24,
                        color: context.colors.ink,
                      ),
                    ),
                  ),
                  if (showNotificationBadge)
                    Positioned(
                      top: -2,
                      right: -2,
                      child: Container(
                        width: 9,
                        height: 9,
                        decoration: BoxDecoration(
                          color: context.colors.coral,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: context.colors.canvas,
                            width: 1.5,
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
    );
  }
}
