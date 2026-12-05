import 'package:flutter/material.dart';
import '../../core/theme/nez_colors.dart';
import 'nez_bouncy_button.dart';

/// Bottom navigation bar — retro-editorial Nez style.
/// Canvas card surface, strokeLight border, ink-active / muted-inactive icons.
/// Navigation: 0=Home, 1=Explore, 2=Perspect, 3=Feed, 4=Profile
class NezBottomNav extends StatelessWidget {
  const NezBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.followedNewsUnreadCount = 0,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;
  final int followedNewsUnreadCount;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
        child: Container(
          height: 72,
          decoration: BoxDecoration(
            color: context.colors.card,
            borderRadius: BorderRadius.circular(34),
            border: Border.all(color: context.colors.strokeLight, width: 1.5),
            boxShadow: [
              BoxShadow(
                color: context.colors.ink.withValues(alpha: 0.08),
                offset: const Offset(0, 6),
                blurRadius: 20,
              ),
              BoxShadow(
                color: context.colors.ink.withValues(alpha: 0.10),
                offset: const Offset(0, 2),
                blurRadius: 0,
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _NavItem(
                assetPath: 'assets/images/home.png',
                label: 'Home',
                index: 0,
                currentIndex: currentIndex,
                onTap: () => onTap(0),
              ),
              _NavItem(
                assetPath: 'assets/images/megaphone.png',
                label: 'Explore',
                index: 1,
                currentIndex: currentIndex,
                onTap: () => onTap(1),
              ),
              _NavItem(
                icon: Icons.newspaper_rounded,
                label: 'Personalized',
                index: 2,
                currentIndex: currentIndex,
                onTap: () => onTap(2),
                unreadCount: followedNewsUnreadCount,
              ),
              _NavItem(
                icon: Icons.lightbulb_outline_rounded,
                label: 'Insights',
                index: 3,
                currentIndex: currentIndex,
                onTap: () => onTap(3),
              ),
              _NavItem(
                assetPath: 'assets/images/user.png',
                label: 'Profile',
                index: 4,
                currentIndex: currentIndex,
                onTap: () => onTap(4),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    this.assetPath,
    this.icon,
    required this.label,
    required this.index,
    required this.currentIndex,
    required this.onTap,
    this.unreadCount = 0,
  }) : assert(
            assetPath != null || icon != null,
            'Either assetPath or icon must be provided');

  final String? assetPath;
  final IconData? icon;
  final String label;
  final int index;
  final int currentIndex;
  final VoidCallback onTap;
  final int unreadCount;

  @override
  Widget build(BuildContext context) {
    final isSelected = index == currentIndex;

    return NezBouncyButton(
      onTap: onTap,
      hitTestBehavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        constraints: const BoxConstraints(minWidth: 44),
        decoration: BoxDecoration(
          color: isSelected ? context.colors.ink : Colors.transparent,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (assetPath != null)
                  Image.asset(
                    assetPath!,
                    width: 24,
                    height: 24,
                    color: isSelected ? context.colors.coral : context.colors.muted,
                    fit: BoxFit.contain,
                  )
                else if (icon != null)
                  Icon(
                    icon,
                    size: 26,
                    color: isSelected ? context.colors.coral : context.colors.muted,
                  ),
              ],
            ),
            // Unread badge
            if (unreadCount > 0)
              Positioned(
                top: 0,
                right: 0,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: context.colors.coral,
                    shape: BoxShape.circle,
                    border: Border.all(color: context.colors.card, width: 1.5),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
