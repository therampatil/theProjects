import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/nez_colors.dart';

/// Side drawer — vertical dark pill with icons, always visible on profile tab.
/// [currentIndex] maps to: 0=Profile, 1=Insights, 2=Saved, 3=Settings, 4=Help, 5=About
/// [onTap] fires with the tapped index.
class NezSideDrawer extends StatelessWidget {
  const NezSideDrawer({
    super.key,
    this.currentIndex = 0,
    this.onTap,
    this.onLogout,
  });

  final int currentIndex;
  final ValueChanged<int>? onTap;
  final VoidCallback? onLogout;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 16,
      top: 0,
      bottom: 0,
      child: Center(
        child: Container(
          width: 56,
          padding: EdgeInsets.symmetric(vertical: 20),
          decoration: BoxDecoration(
            color: context.colors.card,
            borderRadius: BorderRadius.circular(32),
            border: Border.all(color: context.colors.strokeLight, width: 1),
            boxShadow: AppShadows.elevated,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _DrawerIcon(
                assetPath: 'assets/images/user (2).png',
                isActive: currentIndex == 0,
                onTap: () => onTap?.call(0),
              ),
              SizedBox(height: 24),
              _DrawerIcon(
                icon: Icons.insights_rounded,
                isActive: currentIndex == 1,
                onTap: () => onTap?.call(1),
              ),
              SizedBox(height: 24),
              _DrawerIcon(
                icon: Icons.bookmark_rounded,
                isActive: currentIndex == 2,
                onTap: () => onTap?.call(2),
              ),
              SizedBox(height: 24),
              _DrawerIcon(
                assetPath: 'assets/images/setting (1).png',
                isActive: currentIndex == 3,
                onTap: () => onTap?.call(3),
              ),
              SizedBox(height: 24),
              _DrawerIcon(
                assetPath: 'assets/images/help-web-button.png',
                isActive: currentIndex == 4,
                onTap: () => onTap?.call(4),
              ),
              SizedBox(height: 24),
              _DrawerIcon(
                assetPath: 'assets/images/information-button.png',
                isActive: currentIndex == 5,
                onTap: () => onTap?.call(5),
              ),
              SizedBox(height: 24),
              _DrawerIcon(icon: Icons.logout, isActive: false, onTap: onLogout),
            ],
          ),
        ),
      ),
    );
  }
}

class _DrawerIcon extends StatelessWidget {
  const _DrawerIcon({
    this.assetPath,
    this.icon,
    required this.onTap,
    this.isActive = false,
  });

  final String? assetPath;
  final IconData? icon;
  final VoidCallback? onTap;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: isActive ? context.colors.coral.withValues(alpha: 0.2) : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Center(
          child: assetPath != null
              ? Image.asset(
                  assetPath!,
                  width: 22,
                  height: 22,
                  color: isActive ? context.colors.coral : context.colors.muted,
                  fit: BoxFit.contain,
                )
              : Icon(
                  icon,
                  color: isActive ? context.colors.coral : context.colors.muted,
                  size: 22,
                ),
        ),
      ),
    );
  }
}
