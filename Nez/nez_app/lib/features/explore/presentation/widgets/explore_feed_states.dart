import 'package:flutter/material.dart';

import '../../../../core/theme/nez_colors.dart';
import '../../../../core/theme/nez_typography.dart';

class ExploreCaughtUpBanner extends StatelessWidget {
  const ExploreCaughtUpBanner({required this.visible, super.key});

  final bool visible;

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
      child: visible
          ? Container(
              margin: EdgeInsets.fromLTRB(24, 0, 24, 10),
              padding: EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              decoration: BoxDecoration(
                color: context.colors.card,
                border: Border.all(color: context.colors.strokeLight, width: 1.5),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.check_circle_outline_rounded,
                    size: 18,
                    color: context.colors.ink,
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      "You're all caught up!",
                      style: NezTextStyle.body(fontSize: 13),
                    ),
                  ),
                ],
              ),
            )
          : SizedBox.shrink(),
    );
  }
}

class ExploreProgressRail extends StatelessWidget {
  const ExploreProgressRail({
    required this.itemCount,
    required this.currentIndex,
    this.width = 24,
    super.key,
  });

  final int itemCount;
  final int currentIndex;
  final double width;

  @override
  Widget build(BuildContext context) {
    final maxDots = itemCount > 12 ? 12 : itemCount;
    int activeIndex = 0;
    
    if (itemCount > 0) {
      if (itemCount <= 12) {
        activeIndex = currentIndex;
      } else {
        // Proportional mapping: map [0, itemCount - 1] to [0, maxDots - 1]
        activeIndex = ((currentIndex / (itemCount - 1)) * (maxDots - 1)).round();
      }
    }

    return SizedBox(
      width: width,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(maxDots, (index) {
            final isActive = index == activeIndex;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: EdgeInsets.symmetric(vertical: 3),
              width: 6,
              height: isActive ? 22 : 6,
              decoration: BoxDecoration(
                color: isActive
                    ? context.colors.ink
                    : context.colors.muted.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(3),
              ),
            );
          }),
        ),
      ),
    );
  }
}

class ExploreEmptyFeedState extends StatelessWidget {
  const ExploreEmptyFeedState({
    required this.category,
    required this.onBrowseAll,
    super.key,
  });

  final String category;
  final VoidCallback onBrowseAll;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: AlwaysScrollableScrollPhysics(),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.6,
        child: Center(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 40),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (category.toLowerCase() == 'followed news')
                  Image.asset(
                    'assets/images/empty_followed_news.png',
                    width: 160,
                    height: 160,
                    fit: BoxFit.contain,
                  )
                else
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: context.colors.card,
                      shape: BoxShape.circle,
                      border: Border.all(color: context.colors.strokeLight, width: 1.5),
                    ),
                    child: Center(
                      child: Icon(
                        Icons.newspaper_rounded,
                        size: 32,
                        color: context.colors.muted,
                      ),
                    ),
                  ),
                SizedBox(height: 16),
                Text(
                  'Nothing in $category yet',
                  textAlign: TextAlign.center,
                  style: NezTextStyle.displayLarge(fontSize: 20),
                ),
                SizedBox(height: 10),
                Text(
                  'Pull down to refresh, or browse all news.',
                  textAlign: TextAlign.center,
                  style: NezTextStyle.subtitle(),
                ),
                SizedBox(height: 28),
                GestureDetector(
                  onTap: onBrowseAll,
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: context.colors.coral,
                      border: Border.all(
                          color: context.colors.strokeInk, width: 1.5),
                      borderRadius: BorderRadius.circular(40),
                    ),
                    child: Text(
                      'Browse All News',
                      style: NezTextStyle.button(fontSize: 13),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
