import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/nez_colors.dart';
import '../../../core/theme/nez_typography.dart';
import '../../../core/providers/bookmarks_provider.dart';
import '../../../core/providers/shell_tab_provider.dart';
import '../../../core/providers/followed_stories_provider.dart';
import '../../../shared/widgets/nez_bottom_nav.dart';
import '../../../shared/services/interaction_service.dart';
import '../../feed/data/article_model.dart';
import '../../feed/data/feed_provider.dart';
import '../data/analysis_provider.dart';
import '../../../shared/widgets/nez_story_share_sheet.dart';
import 'widgets/impact_actions.dart';
import 'widgets/impact_header.dart';
import 'widgets/impact_pager.dart';

// ──────────────────────────────────────────────
// IMPACT SCREEN
// Horizontally swipeable three-panel deep-dive.
// ──────────────────────────────────────────────
class ImpactScreen extends ConsumerStatefulWidget {
  const ImpactScreen({
    super.key,
    required this.article,
    required this.articleIndex,
  });

  /// Accepts the live API article (from the feed).
  final ApiArticle article;
  final int articleIndex;

  @override
  ConsumerState<ImpactScreen> createState() => _ImpactScreenState();
}

class _ImpactScreenState extends ConsumerState<ImpactScreen> {
  late final PageController _pageController;
  int _currentPage = 0;
  final _openedAt = DateTime.now();
  bool _isFollowing = false;
  double _dragOffset = 0.0;
  final double _dismissThreshold = 120.0;

  static const _panelCount = 4;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.88);
    // Record "view" when the article detail screen opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(interactionServiceProvider).recordView(widget.article.id);
      _checkIfFollowing();
    });
  }

  Future<void> _checkIfFollowing() async {
    if (widget.article.category == null) return;
    try {
      final following = await ref
          .read(followStoryProvider)
          .isFollowing(_generateStoryKey());
      if (mounted) {
        setState(() => _isFollowing = following);
      }
    } catch (e) {
      // Silently fail - not critical
    }
  }

  String _generateStoryKey() {
    // Generate a story key based on article category and title keywords
    final category = widget.article.category ?? 'general';
    final titleWords = widget.article.title
        .toLowerCase()
        .replaceAll(RegExp(r'[^\p{L}\p{N}\s]', unicode: true), '')
        .split(' ')
        .where((w) => w.length > 2)
        .take(3)
        .join('-');
    final keySuffix = titleWords.isNotEmpty ? titleWords : widget.article.id.toString();
    return '$category-$keySuffix';
  }

  Future<void> _toggleFollow() async {
    try {
      final service = ref.read(followStoryProvider);
      final storyKey = _generateStoryKey();

      if (_isFollowing) {
        final stories = await ref.read(followedStoriesProvider.future);
        FollowedStory? story;
        for (final s in stories) {
          if (s.storyKey == storyKey) {
            story = s;
            break;
          }
        }

        if (story == null) {
          setState(() => _isFollowing = false);
          ref.invalidate(followedStoriesProvider);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Follow state refreshed.',
                  style: NezTextStyle.bodySmall(color: context.colors.canvas),
                ),
                backgroundColor: context.colors.ink,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                duration: const Duration(seconds: 2),
              ),
            );
          }
          return;
        }

        await service.unfollowStory(story.id);
        setState(() => _isFollowing = false);
        ref.invalidate(followedStoriesProvider);
        ref.invalidate(followedNewsFeedProvider);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Unfollowed this story.',
                style: NezTextStyle.bodySmall(color: context.colors.canvas),
              ),
              backgroundColor: context.colors.ink,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              duration: const Duration(seconds: 2),
            ),
          );
        }
      } else {
        await service.followStory(
          articleId: widget.article.id,
          storyKey: storyKey,
          storyTitle: widget.article.title,
        );

        setState(() => _isFollowing = true);

        // Invalidate the followed stories list
        ref.invalidate(followedStoriesProvider);
        ref.invalidate(followedNewsFeedProvider);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                "Following this story - you'll see updates in Following tab",
                style: NezTextStyle.bodySmall(color: context.colors.canvas),
              ),
              backgroundColor: context.colors.ink,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              duration: const Duration(seconds: 3),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Failed to follow story. Please try again.',
              style: NezTextStyle.bodySmall(color: context.colors.canvas),
            ),
            backgroundColor: context.colors.ink,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    // Record "read" with actual time spent when the user leaves
    final seconds = DateTime.now().difference(_openedAt).inSeconds.toDouble();
    ref
        .read(interactionServiceProvider)
        .recordRead(widget.article.id, readTimeSeconds: seconds);
    super.dispose();
  }

  ArticleImpact _buildImpact(ApiArticle a) {
    ContextData? contextData;
    ImpactData? impactData;
    AnalysisData? analysisData;

    try {
      if (a.context != null && a.context!.isNotEmpty) {
        contextData = ContextData.fromJson(jsonDecode(a.context!) as Map<String, dynamic>);
      }
    } catch (e) {
      //
    }

    try {
      if (a.impact != null && a.impact!.isNotEmpty) {
        impactData = ImpactData.fromJson(jsonDecode(a.impact!) as Map<String, dynamic>);
      }
    } catch (e) {
      //
    }

    try {
      if (a.analysis != null && a.analysis!.isNotEmpty) {
        analysisData = AnalysisData.fromJson(jsonDecode(a.analysis!) as Map<String, dynamic>);
      }
    } catch (e) {
      //
    }

    return ArticleImpact(
      whatHappened: a.overview?.isNotEmpty == true ? a.overview! : a.title,
      contextData: contextData,
      impactData: impactData,
      analysisData: analysisData,
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasRealData =
        (widget.article.analysis?.isNotEmpty == true) &&
        (widget.article.context?.isNotEmpty == true) &&
        (widget.article.impact?.isNotEmpty == true);

    Widget content;
    if (hasRealData) {
      content = _buildScreen(
        context,
        widget.article,
        isLoading: false,
        hasError: false,
      );
    } else {
      final analysisAsync = ref.watch(analysisProvider(widget.article));
      content = analysisAsync.when(
        data: (result) => _buildScreen(
          context,
          result.article,
          isLoading: false,
          hasError: false,
        ),
        loading: () => _buildScreen(
          context,
          widget.article,
          isLoading: true,
          hasError: false,
        ),
        error: (e, st) => _buildScreen(
          context,
          widget.article,
          isLoading: false,
          hasError: true,
        ),
      );
    }

    return GestureDetector(
      onVerticalDragUpdate: (details) {
        if (details.primaryDelta! > 0) {
          setState(() {
            _dragOffset += details.primaryDelta!;
          });
        }
      },
      onVerticalDragEnd: (details) {
        if (_dragOffset > _dismissThreshold) {
          if (Navigator.of(context).canPop()) {
            Navigator.of(context).pop();
          } else {
            context.go('/home');
          }
        } else {
          setState(() {
            _dragOffset = 0.0;
          });
        }
      },
      child: Transform.translate(
        offset: Offset(0, _dragOffset),
        child: content,
      ),
    );
  }

  Widget _buildScreen(
    BuildContext context,
    ApiArticle enrichedArticle, {
    bool isLoading = false,
    bool hasError = false,
  }) {
    final impact = _buildImpact(enrichedArticle);
    final isBookmarked = ref
        .watch(bookmarksProvider)
        .contains(enrichedArticle.id);
    final currentTab = ref.watch(shellTabProvider);

    return Scaffold(
      backgroundColor: context.colors.canvas,
      bottomNavigationBar: NezBottomNav(
        currentIndex: currentTab,
        onTap: (i) {
          ref.read(shellTabProvider.notifier).state = i;
          if (Navigator.of(context).canPop()) {
            Navigator.of(context).popUntil((route) => route.isFirst);
          } else {
            context.go('/home');
          }
        },
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ImpactHeader(article: enrichedArticle),
            SizedBox(height: 20),
            Expanded(
              child: ImpactCardPager(
                impact: impact,
                article: enrichedArticle,
                isLoading: isLoading,
                hasError: hasError,
                onRetry: () => ref.invalidate(analysisProvider(widget.article)),
                pageController: _pageController,
                currentPage: _currentPage,
                onPageChanged: (p) => setState(() => _currentPage = p),
              ),
            ),
            Padding(
              padding: EdgeInsets.only(top: 16, bottom: 20),
              child: ImpactPageIndicator(
                count: _panelCount,
                current: _currentPage,
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                children: [
                  ImpactIconButton(
                    icon: Icons.share_rounded,
                    onTap: () {
                      NezStoryShareSheet.show(context, article: enrichedArticle);
                      ref
                          .read(interactionServiceProvider)
                          .recordShare(enrichedArticle.id);
                    },
                  ),
                  SizedBox(width: 10),
                  ImpactBookmarkButton(
                    isBookmarked: isBookmarked,
                    onTap: () => ref
                        .read(bookmarkedArticlesProvider.notifier)
                        .toggle(enrichedArticle),
                  ),
                  Spacer(),
                  FollowNewsButton(
                    isFollowing: _isFollowing,
                    onTap: _toggleFollow,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
