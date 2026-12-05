import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/nez_colors.dart';
import '../../../core/theme/nez_typography.dart';
import '../../../shared/widgets/nez_error_state.dart';
import '../../../shared/widgets/nez_shimmer.dart';
import '../../game/presentation/fake_news_game_screen.dart';
import '../../notifications/presentation/notifications_screen.dart';
import '../../search/presentation/search_screen.dart';
import '../data/feed_provider.dart';
import 'controllers/daily_debate_controller.dart';
import 'widgets/nez_home_headline_card.dart';
import 'widgets/the_divide_section.dart';

/// New Home Screen — redesigned with Nez editorial design system.
class NewHomeScreen extends ConsumerStatefulWidget {
  const NewHomeScreen({super.key});

  @override
  ConsumerState<NewHomeScreen> createState() => _NewHomeScreenState();
}

class _NewHomeScreenState extends ConsumerState<NewHomeScreen> {
  late PageController _pageController;
  int _currentPage = 0;
  final double _viewportFraction = 0.88;



  bool _showMaharashtraHeadlines = false;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(
      viewportFraction: _viewportFraction,
      initialPage: 0,
    );
    _pageController.addListener(_onPageScroll);
    // Prefetch Maharashtra headlines so shifting is instantaneous
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(maharashtraHeadlinesProvider);
    });
  }

  void _onPageScroll() {
    if (_pageController.page != null) {
      final page = _pageController.page!.round();
      if (page != _currentPage) {
        setState(() => _currentPage = page);
      }
    }
  }

  void _toggleMaharashtraHeadlines() {
    setState(() {
      _showMaharashtraHeadlines = !_showMaharashtraHeadlines;
      _currentPage = 0;
    });
    if (_pageController.hasClients) {
      _pageController.jumpToPage(0);
    }
  }

  @override
  void dispose() {
    _pageController.removeListener(_onPageScroll);
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _onRefresh() async {
    if (_showMaharashtraHeadlines) {
      ref.invalidate(maharashtraHeadlinesProvider);
      await ref.read(maharashtraHeadlinesProvider.future);
    } else {
      ref.invalidate(homeScreenProvider);
      await ref.read(homeScreenProvider.future);
    }
  }

  @override
  Widget build(BuildContext context) {
    final homeAsync = ref.watch(homeScreenProvider);
    final debateState = ref.watch(dailyDebateControllerProvider);

    return Scaffold(
      backgroundColor: context.colors.canvas,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Top Bar ───────────────────────────────────────────────────
            _NezHomeTopBar(
              showBadge: homeAsync.valueOrNull?.unreadCount != null && homeAsync.valueOrNull!.unreadCount > 0,
              isMaharashtra: _showMaharashtraHeadlines,
              onToggleMaharashtra: _toggleMaharashtraHeadlines,
            ),
            // ── Content ───────────────────────────────────────────────────
            Expanded(
              child: RefreshIndicator(
                color: context.colors.coral,
                backgroundColor: context.colors.card,
                strokeWidth: 2,
                onRefresh: _onRefresh,
                child: SingleChildScrollView(
                  physics: AlwaysScrollableScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 8),
                      // ── Section Header ──────────────────────────────────
                      _SectionHeader(
                        label: 'The Daily 12',
                        isMaharashtra: _showMaharashtraHeadlines,
                      ),
                      SizedBox(height: 20),
                      // ── Headline Card Carousel ──────────────────────────
                      _buildHeadlinesCarousel(context, homeAsync),
                      const SizedBox(height: 28),
                      // ── The Divide ──────────────────────────────────────
                      homeAsync.when(
                        loading: () => const SizedBox.shrink(),
                        error: (_, _) => const SizedBox.shrink(),
                        data: (homeData) {
                          final divideData = homeData.divide;
                          if (divideData == null) return const SizedBox.shrink();
                          return Column(
                            children: [
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 24),
                                child: TheDivideSection(
                                  divideData: divideData,
                                  userVote: debateState.userVote,
                                  onVote: (side) {
                                    if (debateState.userVote == null) {
                                      ref
                                          .read(dailyDebateControllerProvider
                                              .notifier)
                                          .vote(side);
                                    } else {
                                      ref
                                          .read(dailyDebateControllerProvider
                                              .notifier)
                                          .changeVote(side);
                                    }
                                  },
                                ),
                              ),
                              const SizedBox(height: 28),
                            ],
                          );
                        },
                      ),
                      // ── Real or Fake? Game Banner (Bottom of Home Page) ───
                      const _NezGameBanner(
                        key: ValueKey('home_fake_news_game_banner'),
                      ),
                      const SizedBox(height: 36),

                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeadlinesCarousel(BuildContext context, AsyncValue<HomeScreenData> homeAsync) {
    if (_showMaharashtraHeadlines) {
      final maharashtraAsync = ref.watch(maharashtraHeadlinesProvider);
      return maharashtraAsync.when(
        loading: () => const _HomeLoadingState(),
        error: (_, _) => _HomeErrorState(
          onRetry: () => ref.invalidate(maharashtraHeadlinesProvider),
        ),
        data: (articles) => _buildCarouselCards(context, articles),
      );
    }

    return homeAsync.when(
      loading: () => const _HomeLoadingState(),
      error: (_, _) => _HomeErrorState(
        onRetry: () => ref.invalidate(homeScreenProvider),
      ),
      data: (homeData) => _buildCarouselCards(context, homeData.headlines),
    );
  }

  Widget _buildCarouselCards(BuildContext context, List<ApiArticle> articles) {
    final filtered = _filterArticles(articles);
    if (filtered.isEmpty) {
      return const _HomeEmptyState();
    }
    return Column(
      children: [
        SizedBox(
          height: 415,
          child: PageView.builder(
            controller: _pageController,
            physics: const BouncingScrollPhysics(),
            itemCount: filtered.length,
            itemBuilder: (context, index) {
              return AnimatedBuilder(
                animation: _pageController,
                builder: (context, child) {
                  double scale = 1.0;
                  if (_pageController.position.haveDimensions) {
                    final pageOffset = (_pageController.page ?? 0) - index;
                    scale = (1 - (pageOffset.abs() * 0.10)).clamp(0.90, 1.0);
                  }
                  return Transform.scale(
                    scale: scale,
                    child: child,
                  );
                },
                child: NezHomeHeadlineCard(
                  article: filtered[index],
                  index: index,
                  total: filtered.length,
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 16),
        // ── Page indicator ─────────────────────────
        _PageDots(
          count: filtered.length.clamp(0, 12),
          current: _currentPage,
        ),
      ],
    );
  }

  List<ApiArticle> _filterArticles(List<ApiArticle> all) {
    return all.take(12).toList();
  }
}

// ─── Top Bar (Nez-themed) ─────────────────────────────────────────────────────

// ─── Top Bar (Nez-themed) ─────────────────────────────────────────────────────

class _NezHomeTopBar extends StatelessWidget {
  const _NezHomeTopBar({
    required this.showBadge,
    required this.isMaharashtra,
    required this.onToggleMaharashtra,
  });

  final bool showBadge;
  final bool isMaharashtra;
  final VoidCallback onToggleMaharashtra;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(24, 18, 24, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Image.asset(
            'assets/images/nez_logo.png',
            height: 30,
            fit: BoxFit.contain,
          ),
          Spacer(),

          // Maharashtra headlines toggle button
          _MaharashtraButton(
            key: const ValueKey('maharashtra_shift_button'),
            isMaharashtra: isMaharashtra,
            onToggle: onToggleMaharashtra,
          ),
          SizedBox(width: 10),

          // Search icon
          GestureDetector(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => SearchScreen()),
            ),
            child: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: context.colors.card,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: context.colors.strokeLight, width: 1.5),
              ),
              child: Center(
                child: Image.asset(
                  'assets/images/search.png',
                  width: 20,
                  height: 20,
                  color: context.colors.ink,
                ),
              ),
            ),
          ),
          SizedBox(width: 10),
          // Notification icon
          GestureDetector(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => NotificationsScreen()),
            ),
            child: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: context.colors.card,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: context.colors.strokeLight, width: 1.5),
              ),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Center(
                    child: Image.asset(
                      'assets/images/notification.png',
                      width: 20,
                      height: 20,
                      color: context.colors.ink,
                    ),
                  ),
                  if (showBadge)
                    Positioned(
                      top: 8,
                      right: 8,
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


// ─── Section Header ───────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.label,
    required this.isMaharashtra,
  });

  final String label;
  final bool isMaharashtra;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: NezTextStyle.eyebrow(
              color: context.colors.muted,
              fontSize: 10,
            ),
          ),
          SizedBox(height: 2),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                label == 'The Daily 12' ? 'Top Headlines' : label,
                style: NezTextStyle.displayLarge(fontSize: 32),
              ),
              if (label == 'The Daily 12') ...[
                SizedBox(width: 12),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: context.colors.yellow,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Tap Card',
                    style: NezTextStyle.bodySmall(
                      color: Colors.black,
                      fontSize: 10,
                    ).copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

// ─── Real or Fake? Game Banner ────────────────────────────────────────────────

class _NezGameBanner extends StatefulWidget {
  const _NezGameBanner({super.key});

  @override
  State<_NezGameBanner> createState() => _NezGameBannerState();
}

class _NezGameBannerState extends State<_NezGameBanner> {
  bool _pressed = false;

  void _openGame(BuildContext context) {
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const FakeNewsGameScreen(),
        transitionsBuilder: (context, anim, secondaryAnimation, child) {
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 1),
              end: Offset.zero,
            ).animate(
                CurvedAnimation(parent: anim, curve: Curves.easeOutCubic)),
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) {
          setState(() => _pressed = false);
          _openGame(context);
        },
        onTapCancel: () => setState(() => _pressed = false),
        child: AnimatedScale(
          scale: _pressed ? 0.97 : 1.0,
          duration: const Duration(milliseconds: 100),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            decoration: BoxDecoration(
              color: colors.card,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: colors.strokeLight,
                width: 1.8,
              ),
              boxShadow: [
                BoxShadow(
                  color: colors.ink.withValues(alpha: 0.08),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
                BoxShadow(
                  color: colors.ink.withValues(alpha: 0.08),
                  blurRadius: 0,
                  offset: const Offset(4, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                // Icon badge
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: colors.coral.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: colors.coral.withValues(alpha: 0.35),
                      width: 1.5,
                    ),
                  ),
                  child: Center(
                    child: Icon(
                      Icons.quiz_rounded,
                      color: colors.coral,
                      size: 24,
                    ),
                  ),
                ),
                const SizedBox(width: 16),

                // Text content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: colors.coral.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: colors.coral.withValues(alpha: 0.35),
                                width: 1,
                              ),
                            ),
                            child: Text(
                              'DAILY GAME',
                              style: GoogleFonts.nunito(
                                fontSize: 9,
                                fontWeight: FontWeight.w900,
                                color: colors.coral,
                                letterSpacing: 1,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: colors.success,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'LIVE',
                            style: GoogleFonts.nunito(
                              fontSize: 9,
                              fontWeight: FontWeight.w900,
                              color: colors.success,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Real or Fake?',
                        style: GoogleFonts.playfairDisplay(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: colors.ink,
                          height: 1.15,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Can you spot the fake headline? 5 cards, swipe to play.',
                        style: GoogleFonts.nunito(
                          fontSize: 12,
                          color: colors.muted,
                          fontWeight: FontWeight.w600,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),

                // Arrow chevron
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: colors.coral.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: colors.coral.withValues(alpha: 0.35),
                      width: 1.5,
                    ),
                  ),
                  child: Icon(
                    Icons.arrow_forward_rounded,
                    color: colors.coral,
                    size: 18,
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

// ─── Language Toggle Button (EN / मराठी) ──────────────────────────────────────

class _MaharashtraButton extends StatelessWidget {
  const _MaharashtraButton({
    super.key,
    required this.isMaharashtra,
    required this.onToggle,
  });

  final bool isMaharashtra;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return GestureDetector(
      onTap: onToggle,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: isMaharashtra ? colors.coral : colors.card,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isMaharashtra ? colors.coral : colors.strokeLight,
            width: 1.5,
          ),
          boxShadow: isMaharashtra
              ? [
                  BoxShadow(
                    color: colors.coral.withValues(alpha: 0.35),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.location_on_outlined,
              size: 14,
              color: isMaharashtra ? Colors.white : colors.ink,
            ),
            const SizedBox(width: 4),
            Text(
              'Maharashtra',
              style: GoogleFonts.nunito(
                fontSize: 12,
                fontWeight: isMaharashtra ? FontWeight.w900 : FontWeight.w700,
                color: isMaharashtra ? Colors.white : colors.ink,
                letterSpacing: 0.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Page Dots ────────────────────────────────────────────────────────────────

class _PageDots extends StatelessWidget {
  const _PageDots({required this.count, required this.current});
  final int count;
  final int current;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (i) {
        final isActive = i == current;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
          margin: EdgeInsets.symmetric(horizontal: 4),
          width: isActive ? 22 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: isActive ? context.colors.ink : context.colors.strokeLight,
            borderRadius: BorderRadius.circular(999),
          ),
        );
      }),
    );
  }
}

// ─── Loading / Error / Empty States ──────────────────────────────────────────

class _HomeLoadingState extends StatelessWidget {
  const _HomeLoadingState();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 415,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: NeverScrollableScrollPhysics(),
        itemCount: 2,
        padding: EdgeInsets.symmetric(horizontal: 24),
        itemBuilder: (context, index) {
          return Container(
            width: MediaQuery.of(context).size.width * 0.82,
            margin: EdgeInsets.only(right: 16),
            decoration: BoxDecoration(
              color: context.colors.card,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: context.colors.strokeLight, width: 1.8),
            ),
            child: NezShimmer(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // header band
                  Container(
                    height: 60,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
                    ),
                  ),
                  SizedBox(height: 20),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        NezShimmerBlock(width: 200, height: 20),
                        SizedBox(height: 8),
                        NezShimmerBlock(width: 250, height: 20),
                        SizedBox(height: 8),
                        NezShimmerBlock(width: 150, height: 20),
                        SizedBox(height: 24),
                        NezShimmerBlock(width: double.infinity, height: 120, borderRadius: 14),
                        SizedBox(height: 24),
                        NezShimmerBlock(width: 100, height: 16),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _HomeErrorState extends StatelessWidget {
  const _HomeErrorState({required this.onRetry});
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: NezErrorState(
        message: 'Failed to load headlines.\nPull down to refresh or tap retry.',
        onRetry: onRetry,
      ),
    );
  }
}

class _HomeEmptyState extends StatelessWidget {
  const _HomeEmptyState();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24, vertical: 40),
      child: Center(
        child: Column(
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: context.colors.card,
                shape: BoxShape.circle,
                border: Border.all(color: context.colors.strokeLight, width: 1.5),
              ),
              child: Icon(Icons.newspaper_rounded,
                  size: 36, color: context.colors.muted),
            ),
            SizedBox(height: 16),
            Text(
              'No stories here yet',
              style: NezTextStyle.displayLarge(fontSize: 22),
            ),
            SizedBox(height: 8),
            Text(
              'Pull down to refresh your feed.',
              style: NezTextStyle.subtitle(),
            ),
          ],
        ),
      ),
    );
  }
}
