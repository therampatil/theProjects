import 'package:flutter/material.dart';

import '../../../../core/theme/nez_colors.dart';
import '../../../../core/theme/nez_typography.dart';

class ImpactIconButton extends StatelessWidget {
  const ImpactIconButton({
    required this.icon,
    required this.onTap,
    super.key,
  });

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 46,
        height: 46,
        decoration: BoxDecoration(
          color: context.colors.card,
          border: Border.all(color: context.colors.strokeLight, width: 1.5),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Center(
          child: Icon(
            icon,
            size: 20,
            color: context.colors.ink,
          ),
        ),
      ),
    );
  }
}

class ImpactBookmarkButton extends StatelessWidget {
  const ImpactBookmarkButton({
    required this.isBookmarked,
    required this.onTap,
    super.key,
  });

  final bool isBookmarked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 46,
        height: 46,
        decoration: BoxDecoration(
          color: isBookmarked ? context.colors.ink : context.colors.card,
          border: Border.all(color: context.colors.strokeLight, width: 1.5),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Center(
          child: Icon(
            isBookmarked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
            size: 20,
            color: isBookmarked ? context.colors.yellow : context.colors.ink,
          ),
        ),
      ),
    );
  }
}

class FollowNewsButton extends StatelessWidget {
  const FollowNewsButton({
    required this.onTap,
    required this.isFollowing,
    super.key,
  });

  final VoidCallback onTap;
  final bool isFollowing;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        decoration: BoxDecoration(
          color: isFollowing ? context.colors.ink : context.colors.coral,
          border: Border.all(
            color: context.colors.strokeInk,
            width: 1.5,
          ),
          borderRadius: BorderRadius.circular(40),
          boxShadow: isFollowing
              ? []
              : [
                  BoxShadow(
                    color: context.colors.coralGlow,
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isFollowing ? Icons.check_rounded : Icons.add_rounded,
              size: 15,
              color: Colors.white,
            ),
            SizedBox(width: 6),
            Text(
              isFollowing ? 'Following' : 'Follow News',
              style: NezTextStyle.button(fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}
