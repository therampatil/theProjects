import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/nez_colors.dart';
import '../../../../core/theme/nez_typography.dart';
import '../../data/feed_provider.dart';
import 'headline_card.dart';

class DailyTwelveSection extends StatelessWidget {
  const DailyTwelveSection({
    required this.headlinesAsync,
    required this.pageController,
    required this.currentPage,
    required this.onRetry,
    super.key,
  });

  final AsyncValue<List<ApiArticle>> headlinesAsync;
  final PageController pageController;
  final int currentPage;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _DailyTwelveHeader(),
        SizedBox(height: 24),

        headlinesAsync.when(
          loading: () => Center(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 48),
              child: CircularProgressIndicator(
                color: context.colors.coral,
                strokeWidth: 2.5,
              ),
            ),
          ),

          error: (_, _) => _DailyTwelveError(onRetry: onRetry),

          data: (articles) {
            final top12 = articles.take(12).toList();
            if (top12.isEmpty) return const _DailyTwelveEmptyState();

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Card carousel ──────────────────────────────────────────
                SizedBox(
                  height: 640,
                  child: PageView.builder(
                    controller: pageController,
                    physics: BouncingScrollPhysics(),
                    itemCount: top12.length,
                    itemBuilder: (context, index) {
                      return AnimatedBuilder(
                        animation: pageController,
                        builder: (context, child) {
                          double value = 1.0;
                          if (pageController.position.haveDimensions) {
                            value = (pageController.page ?? 0) - index;
                            value =
                                (1 - (value.abs() * 0.12)).clamp(0.88, 1.0);
                          }
                          return Center(
                            child: FractionallySizedBox(
                              widthFactor: 1.1,
                              child: Transform.scale(
                                scale: value,
                                child: Opacity(
                                  opacity: value,
                                  child: child,
                                ),
                              ),
                            ),
                          );
                        },
                        child: HeadlineCard(
                          article: top12[index],
                          index: index,
                        ),
                      );
                    },
                  ),
                ),

                SizedBox(height: 16),

                // ── Page indicator dots ────────────────────────────────────
                LayoutBuilder(
                  builder: (context, constraints) {
                    const dotSize = 8.0;
                    const spacing = 8.0;
                    const activeWidth = 28.0;

                    final totalWidth =
                        top12.length * dotSize + (top12.length - 1) * spacing;
                    final startX =
                        (constraints.maxWidth - totalWidth) / 2;
                    final step = dotSize + spacing;
                    final activeX = startX + (currentPage * step);

                    return SizedBox(
                      height: 10,
                      child: Stack(
                        children: [
                          // Background dots
                          Positioned(
                            left: startX,
                            child: Row(
                              children: List.generate(top12.length, (_) {
                                return Container(
                                  margin: EdgeInsets.symmetric(
                                      horizontal: 4),
                                  width: dotSize,
                                  height: dotSize,
                                  decoration: BoxDecoration(
                                    color: context.colors.muted
                                        .withValues(alpha: 0.25),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                );
                              }),
                            ),
                          ),
                          // Active indicator pill (ink → coral gradient)
                          AnimatedPositioned(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeOutCubic,
                            left: activeX,
                            child: Container(
                              width: activeWidth,
                              height: dotSize,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(999),
                                gradient: LinearGradient(
                                  colors: [context.colors.ink, context.colors.coral],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),

                SizedBox(height: 8),
              ],
            );
          },
        ),
      ],
    );
  }
}

// ── Header ─────────────────────────────────────────────────────────────────────

class _DailyTwelveHeader extends StatelessWidget {
  const _DailyTwelveHeader();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'TODAY\'S PICKS',
            style: NezTextStyle.eyebrow(color: context.colors.muted, fontSize: 10),
          ),
          SizedBox(height: 4),
          Text(
            'The Daily 12',
            style: NezTextStyle.displayLarge(fontSize: 38),
          ),
          SizedBox(height: 10),
          Container(
            width: 72,
            height: 5,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              gradient: LinearGradient(
                colors: [context.colors.coral, context.colors.yellow],
              ),
            ),
          ),
          SizedBox(height: 6),
        ],
      ),
    );
  }
}

// ── Error ──────────────────────────────────────────────────────────────────────

class _DailyTwelveError extends StatelessWidget {
  const _DailyTwelveError({required this.onRetry});
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        child: Container(
          padding: EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: context.colors.card,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: context.colors.strokeLight, width: 1.5),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: context.colors.canvas,
                  shape: BoxShape.circle,
                  border: Border.all(color: context.colors.strokeLight, width: 1.5),
                ),
                child: Icon(Icons.newspaper_rounded,
                    size: 28, color: context.colors.muted),
              ),
              SizedBox(height: 14),
              Text('Failed to load headlines',
                  style: NezTextStyle.displayLarge(fontSize: 20)),
              SizedBox(height: 8),
              Text(
                'Pull down to refresh or retry the request.',
                textAlign: TextAlign.center,
                style: NezTextStyle.subtitle(fontSize: 13),
              ),
              SizedBox(height: 18),
              GestureDetector(
                onTap: onRetry,
                child: Container(
                  padding: EdgeInsets.symmetric(
                      horizontal: 28, vertical: 12),
                  decoration: BoxDecoration(
                    color: context.colors.coral,
                    borderRadius: BorderRadius.circular(40),
                    border:
                        Border.all(color: context.colors.strokeInk, width: 1.5),
                    boxShadow: [
                      BoxShadow(
                        color: context.colors.coralGlow,
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Text('Retry', style: NezTextStyle.button()),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Empty State ────────────────────────────────────────────────────────────────

class _DailyTwelveEmptyState extends StatelessWidget {
  const _DailyTwelveEmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        child: Container(
          padding: EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: context.colors.card,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: context.colors.strokeLight, width: 1.5),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: context.colors.canvas,
                  shape: BoxShape.circle,
                  border: Border.all(color: context.colors.strokeLight, width: 1.5),
                ),
                child: Icon(Icons.newspaper_rounded,
                    size: 32, color: context.colors.muted),
              ),
              SizedBox(height: 16),
              Text('No headlines yet',
                  style: NezTextStyle.displayLarge(fontSize: 22)),
              SizedBox(height: 6),
              Text(
                'Check back soon for today\'s top stories.',
                textAlign: TextAlign.center,
                style: NezTextStyle.subtitle(fontSize: 13),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
