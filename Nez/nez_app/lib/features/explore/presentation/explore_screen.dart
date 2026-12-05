import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/nez_colors.dart';
import '../../../core/theme/nez_typography.dart';
import '../../../shared/widgets/nez_page_header.dart';
import '../../../core/providers/bookmarks_provider.dart';
import '../../../core/providers/hidden_articles_provider.dart';
import '../../feed/data/feed_provider.dart';
import '../../onboarding/data/preferences_provider.dart';
import 'widgets/explore_article_page.dart';
import 'widgets/explore_feed_states.dart';

const _feedCategories = [
  'For You',
  'Maharashtra',
  'Technology',
  'Laws',
  'Business',
  'Money',
  'Society',
  'Global',
  'Environment',
  'Career',
  'Social',
  'Education',
];

class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key});

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen> {
  int _selectedCategory = 0;
  int _currentArticleIndex = 0;
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onCategoryTap(int index) {
    setState(() {
      _selectedCategory = index;
      _currentArticleIndex = 0;
    });
    if (_pageController.hasClients) {
      _pageController.jumpToPage(0);
    }
  }

  void _onHorizontalSwipe(DragEndDetails details) {
    const threshold = 80.0;
    final velocity = details.primaryVelocity ?? 0;
    if (velocity > threshold && _selectedCategory > 0) {
      _onCategoryTap(_selectedCategory - 1);
    } else if (velocity < -threshold &&
        _selectedCategory < _feedCategories.length - 1) {
      _onCategoryTap(_selectedCategory + 1);
    }
  }

  List<ApiArticle> _filteredArticles(
    List<ApiArticle> all,
    List<String> userPrefs,
  ) {
    if (all.isEmpty) return [];
    final category = _feedCategories[_selectedCategory];

    if (category == 'For You' || category == 'Followed News') {
      if (userPrefs.isEmpty) return all;
      final matched = all.where((article) {
        return userPrefs.any(
          (pref) =>
              (article.category ?? '').trim().toLowerCase() ==
              pref.trim().toLowerCase(),
        );
      }).toList();
      return matched.isEmpty ? all : matched;
    }

    if (category == 'Maharashtra') {
      return all;
    }

    if (category == 'News Feed') return all;
    if (category == 'The Daily 12') return all.take(12).toList();

    return all.where((article) {
      return (article.category ?? '').trim().toLowerCase() ==
          category.trim().toLowerCase();
    }).toList();
  }

  Future<void> _onRefresh() async {
    final selectedCategory = _feedCategories[_selectedCategory];
    if (selectedCategory == 'Maharashtra') {
      ref.invalidate(maharashtraFeedProvider);
      await ref.read(maharashtraFeedProvider.future);
      return;
    }
    ref.invalidate(feedProvider);
    if (selectedCategory == 'The Daily 12') {
      ref.invalidate(headlinesProvider);
    }
    await ref.read(feedProvider.future);
    if (selectedCategory == 'The Daily 12') {
      await ref.read(headlinesProvider.future);
    }
  }

  IconData _getCategoryIcon(String category) {
    switch (category.trim().toLowerCase()) {
      case 'for you':
      case 'followed news':
        return Icons.star_rounded;
      case 'maharashtra':
        return Icons.location_city_rounded;
      case 'news feed':
        return Icons.feed_rounded;
      case 'the daily 12':
        return Icons.today_rounded;
      case 'laws':
        return Icons.gavel_rounded;
      case 'business':
        return Icons.business_center_rounded;
      case 'technology':
        return Icons.computer_rounded;
      case 'money':
        return Icons.currency_rupee_rounded;
      case 'society':
        return Icons.groups_rounded;
      case 'global':
        return Icons.public_rounded;
      case 'environment':
        return Icons.eco_rounded;
      case 'career':
        return Icons.work_rounded;
      case 'social':
        return Icons.people_rounded;
      case 'education':
        return Icons.school_rounded;
      default:
        return Icons.article_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedCategory = _feedCategories[_selectedCategory];
    final isDailyTwelve = selectedCategory == 'The Daily 12';
    final isMaharashtra = selectedCategory == 'Maharashtra';
    final bookmarked = ref.watch(bookmarksProvider);
    final feedAsync = isMaharashtra
        ? ref.watch(maharashtraFeedProvider)
        : ref.watch(feedProvider);
    final headlinesAsync = isDailyTwelve
        ? ref.watch(headlinesProvider)
        : AsyncValue.data(<ApiArticle>[]);
    ref.watch(bookmarkedArticlesProvider);

    return Scaffold(
      backgroundColor: context.colors.canvas,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(height: 20),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24),
              child: NezPageHeader(
                eyebrow: 'DISCOVER',
                title: 'Explore',
              ),
            ),
            SizedBox(height: 16),
              // ── Category Row ─────────────────────────────────────────────
              SizedBox(
                height: 82,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: EdgeInsets.symmetric(horizontal: 24),
                  physics: BouncingScrollPhysics(),
                  itemCount: _feedCategories.length,
                  separatorBuilder: (_, _) => SizedBox(width: 14),
                  itemBuilder: (context, index) {
                    final catLabel = _feedCategories[index];
                    final isSelected = _selectedCategory == index;
                    return GestureDetector(
                      onTap: () => _onCategoryTap(index),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isSelected ? context.colors.ink : context.colors.card,
                              border: Border.all(
                                color: isSelected
                                    ? context.colors.ink
                                    : context.colors.strokeLight,
                                width: isSelected ? 2.0 : 1.5,
                              ),
                              boxShadow: isSelected
                                  ? [
                                      BoxShadow(
                                        color: context.colors.ink.withValues(alpha: 0.18),
                                        blurRadius: 12,
                                        offset: Offset(0, 4),
                                      ),
                                    ]
                                  : [],
                            ),
                            child: Icon(
                              _getCategoryIcon(catLabel),
                              size: 22,
                              color: isSelected ? context.colors.coral : context.colors.muted,
                            ),
                          ),
                          SizedBox(height: 6),
                          Text(
                            catLabel,
                            style: GoogleFonts.nunito(
                              fontSize: 10,
                              fontWeight: isSelected
                                  ? FontWeight.w900
                                  : FontWeight.w700,
                              color: isSelected ? context.colors.ink : context.colors.muted,
                              letterSpacing: 0.3,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              SizedBox(height: 12),
              Expanded(
                child: feedAsync.when(
                  loading: () => Center(
                    child: CircularProgressIndicator(
                      color: context.colors.coral,
                      strokeWidth: 2.5,
                    ),
                  ),
                  error: (error, _) => _ExploreErrorState(
                    message: isMaharashtra
                        ? 'Failed to load Maharashtra news'
                        : 'Failed to load feed',
                    onRetry: () => ref.invalidate(
                      isMaharashtra ? maharashtraFeedProvider : feedProvider,
                    ),
                  ),
                  data: (allArticles) {
                    if (isDailyTwelve) {
                      return headlinesAsync.when(
                        loading: () => Center(
                          child: CircularProgressIndicator(
                            color: context.colors.coral,
                            strokeWidth: 2.5,
                          ),
                        ),
                        error: (e, s) => _ExploreErrorState(
                          message: 'Failed to load headlines',
                          onRetry: () => ref.invalidate(headlinesProvider),
                        ),
                        data: (headlineArticles) {
                          final userPrefs =
                              ref.watch(preferencesProvider).valueOrNull ?? [];
                          final hiddenIds = ref.watch(hiddenArticlesProvider);
                          final filtered =
                              _filteredArticles(headlineArticles, userPrefs)
                                  .where((a) => !hiddenIds.contains(a.id))
                                  .toList();
                          final atEnd = filtered.isNotEmpty &&
                              _currentArticleIndex == filtered.length - 1;
                          return _ExploreBody(
                            filtered: filtered,
                            currentCategory: selectedCategory,
                            currentArticleIndex: _currentArticleIndex,
                            onSwipeCategory: _onHorizontalSwipe,
                            onRefresh: _onRefresh,
                            onBrowseAll: () => _onCategoryTap(1),
                            onPageChanged: (index) => setState(
                                () => _currentArticleIndex = index),
                            pageController: _pageController,
                            bookmarked: bookmarked,
                            ref: ref,
                            atEnd: atEnd,
                          );
                        },
                      );
                    }

                    final userPrefs =
                        ref.watch(preferencesProvider).valueOrNull ?? [];
                    final hiddenIds = ref.watch(hiddenArticlesProvider);
                    final filtered =
                        _filteredArticles(allArticles, userPrefs)
                            .where((a) => !hiddenIds.contains(a.id))
                            .toList();
                    final atEnd = filtered.isNotEmpty &&
                        _currentArticleIndex == filtered.length - 1;

                    return _ExploreBody(
                      filtered: filtered,
                      currentCategory: selectedCategory,
                      currentArticleIndex: _currentArticleIndex,
                      onSwipeCategory: _onHorizontalSwipe,
                      onRefresh: _onRefresh,
                      onBrowseAll: () => _onCategoryTap(1),
                      onPageChanged: (index) =>
                          setState(() => _currentArticleIndex = index),
                      pageController: _pageController,
                      bookmarked: bookmarked,
                      ref: ref,
                      atEnd: atEnd,
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}


// ── Error State ────────────────────────────────────────────────────────────────

class _ExploreErrorState extends StatelessWidget {
  const _ExploreErrorState(
      {required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, style: NezTextStyle.displayLarge(fontSize: 20)),
            SizedBox(height: 12),
            GestureDetector(
              onTap: onRetry,
              child: Container(
                padding:
                    EdgeInsets.symmetric(horizontal: 28, vertical: 12),
                decoration: BoxDecoration(
                  color: context.colors.coral,
                  borderRadius: BorderRadius.circular(40),
                  border:
                      Border.all(color: context.colors.strokeInk, width: 1.5),
                ),
                child: Text('Retry', style: NezTextStyle.button()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Explore Body ───────────────────────────────────────────────────────────────

class _ExploreBody extends StatelessWidget {
  const _ExploreBody({
    required this.filtered,
    required this.currentCategory,
    required this.currentArticleIndex,
    required this.onSwipeCategory,
    required this.onRefresh,
    required this.onBrowseAll,
    required this.onPageChanged,
    required this.pageController,
    required this.bookmarked,
    required this.ref,
    required this.atEnd,
  });

  final List<ApiArticle> filtered;
  final String currentCategory;
  final int currentArticleIndex;
  final GestureDragEndCallback onSwipeCategory;
  final Future<void> Function() onRefresh;
  final VoidCallback onBrowseAll;
  final ValueChanged<int> onPageChanged;
  final PageController pageController;
  final Set<int> bookmarked;
  final WidgetRef ref;
  final bool atEnd;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onHorizontalDragEnd: onSwipeCategory,
      behavior: HitTestBehavior.translucent,
      child: Column(
        children: [
          ExploreCaughtUpBanner(visible: atEnd),
          Expanded(
            child: RefreshIndicator(
              color: context.colors.coral,
              backgroundColor: context.colors.card,
              strokeWidth: 2,
              onRefresh: onRefresh,
              child: filtered.isEmpty
                  ? ExploreEmptyFeedState(
                      category: currentCategory,
                      onBrowseAll: onBrowseAll,
                    )
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        ExploreProgressRail(
                          itemCount: filtered.length,
                          currentIndex: currentArticleIndex,
                        ),
                        Expanded(
                          child: PageView.builder(
                            controller: pageController,
                            scrollDirection: Axis.vertical,
                            physics: PageScrollPhysics(),
                            onPageChanged: onPageChanged,
                            itemCount: filtered.length,
                            itemBuilder: (context, index) {
                              return ExploreArticlePage(
                                article: filtered[index],
                                articleIndex: index,
                                total: filtered.length,
                                isVisible: index == currentArticleIndex,
                                isBookmarked: bookmarked.contains(
                                  filtered[index].id,
                                ),
                                onBookmarkTap: () => ref
                                    .read(bookmarkedArticlesProvider.notifier)
                                    .toggle(filtered[index]),
                                onSwipeUp: () {
                                  if (pageController.hasClients &&
                                      index < filtered.length - 1) {
                                    pageController.animateToPage(
                                      index + 1,
                                      duration: const Duration(
                                          milliseconds: 300),
                                      curve: Curves.easeInOut,
                                    );
                                  }
                                },
                              );
                            },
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
