import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/bookmarks_provider.dart';
import '../../../../core/theme/nez_colors.dart';
import '../../../../core/theme/nez_typography.dart';
import '../../../feed/data/feed_provider.dart';
import '../../../explore/presentation/widgets/explore_article_page.dart';
import '../../../../shared/widgets/nez_staggered_list_item.dart';

// ── Search Bar Section ─────────────────────────────────────────────────────────

class SearchBarSection extends StatelessWidget {
  const SearchBarSection({
    required this.controller,
    required this.focusNode,
    required this.onClear,
    required this.onBack,
    required this.onSubmitted,
    super.key,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final VoidCallback onClear;
  final VoidCallback onBack;
  final ValueChanged<String> onSubmitted;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(24, 18, 24, 14),
      child: Row(
        children: [
          // Back button
          GestureDetector(
            onTap: onBack,
            behavior: HitTestBehavior.opaque,
            child: Container(
              width: 42,
              height: 48,
              decoration: BoxDecoration(
                color: context.colors.card,
                borderRadius: BorderRadius.circular(14),
                border:
                    Border.all(color: context.colors.strokeLight, width: 1.5),
              ),
              child: Center(
                child: Icon(Icons.arrow_back_rounded,
                    size: 20, color: context.colors.ink),
              ),
            ),
          ),
          SizedBox(width: 12),
          // Search field
          Expanded(
            child: Container(
              height: 48,
              decoration: BoxDecoration(
                color: context.colors.card,
                border: Border.all(color: context.colors.strokeLight, width: 1.5),
                borderRadius: BorderRadius.circular(40),
                boxShadow: [
                  BoxShadow(
                    color: context.colors.ink.withValues(alpha: 0.04),
                    offset: Offset(0, 2),
                    blurRadius: 8,
                  ),
                ],
              ),
              child: Row(
                children: [
                  SizedBox(width: 14),
                  Image.asset(
                    'assets/images/search.png',
                    width: 18,
                    height: 18,
                    color: context.colors.muted,
                    fit: BoxFit.contain,
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: controller,
                      focusNode: focusNode,
                      style: NezTextStyle.body(fontSize: 15),
                      decoration: InputDecoration(
                        hintText: 'Search news, topics, sources...',
                        hintStyle: NezTextStyle.hint(fontSize: 14),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                      ),
                      textInputAction: TextInputAction.search,
                      onSubmitted: onSubmitted,
                      cursorColor: context.colors.lavender,
                      cursorWidth: 1.5,
                    ),
                  ),
                  ValueListenableBuilder<TextEditingValue>(
                    valueListenable: controller,
                    builder: (context, value, child) {
                      if (value.text.isEmpty) {
                        return SizedBox(width: 12);
                      }
                      return GestureDetector(
                        onTap: onClear,
                        behavior: HitTestBehavior.opaque,
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 12),
                          child: Container(
                            width: 22,
                            height: 22,
                            decoration: BoxDecoration(
                              color: context.colors.strokeLight,
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Icon(Icons.close_rounded,
                                  size: 14, color: context.colors.muted),
                            ),
                          ),
                        ),
                      );
                    },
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

// ── Search Idle Body ─────────────────────────────────────────────────────────

class SearchIdleBody extends StatelessWidget {
  const SearchIdleBody({
    required this.recents,
    required this.trendingTopics,
    required this.onRecentTap,
    required this.onClearRecent,
    required this.onClearAll,
    required this.onTopicTap,
    super.key,
  });

  final List<String> recents;
  final List<String> trendingTopics;
  final ValueChanged<String> onRecentTap;
  final ValueChanged<String> onClearRecent;
  final VoidCallback onClearAll;
  final ValueChanged<String> onTopicTap;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: BouncingScrollPhysics(),
      padding: EdgeInsets.fromLTRB(24, 4, 24, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (recents.isNotEmpty) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'HISTORY',
                      style: NezTextStyle.eyebrow(
                          color: context.colors.muted, fontSize: 10),
                    ),
                    SizedBox(height: 1),
                    Text('Recent Searches',
                        style: NezTextStyle.displayLarge(fontSize: 20)),
                  ],
                ),
                GestureDetector(
                  onTap: onClearAll,
                  behavior: HitTestBehavior.opaque,
                  child: Text(
                    'Clear all',
                    style: NezTextStyle.bodySmall(
                      fontSize: 12,
                      color: context.colors.lavender,
                    ).copyWith(
                      decoration: TextDecoration.underline,
                      decorationColor: context.colors.lavender,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                color: context.colors.card,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: context.colors.strokeLight, width: 1.5),
              ),
              child: Column(
                children: recents.asMap().entries.map((entry) {
                  final isLast = entry.key == recents.length - 1;
                  return Column(
                    children: [
                      _RecentTile(
                        text: entry.value,
                        onTap: () => onRecentTap(entry.value),
                        onDismiss: () => onClearRecent(entry.value),
                      ),
                      if (!isLast)
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16),
                          child: Container(
                              height: 1, color: context.colors.strokeLight),
                        ),
                    ],
                  );
                }).toList(),
              ),
            ),
            SizedBox(height: 28),
          ],

          // Trending Topics
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'DISCOVER',
                style: NezTextStyle.eyebrow(
                    color: context.colors.muted, fontSize: 10),
              ),
              SizedBox(height: 1),
              Text('Trending Topics',
                  style: NezTextStyle.displayLarge(fontSize: 20)),
            ],
          ),
          SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: trendingTopics.map((topic) {
              return _TopicChip(
                  label: topic, onTap: () => onTopicTap(topic));
            }).toList(),
          ),
        ],
      ),
    );
  }
}

// ── Search Results Body ────────────────────────────────────────────────────────

class SearchResultsBody extends StatelessWidget {
  const SearchResultsBody({
    required this.query,
    required this.results,
    required this.bookmarked,
    required this.ref,
    super.key,
  });

  final String query;
  final List<ApiArticle> results;
  final Set<int> bookmarked;
  final WidgetRef ref;

  @override
  Widget build(BuildContext context) {
    if (results.isEmpty) {
      return SearchEmptyResults(query: query);
    }

    return ListView.separated(
      padding: EdgeInsets.fromLTRB(24, 4, 24, 40),
      physics: BouncingScrollPhysics(),
      itemCount: results.length,
      separatorBuilder: (context, index) => SizedBox(height: 14),
      itemBuilder: (context, index) {
        final article = results[index];
        final isBookmarked = bookmarked.contains(article.id);
        Future<void> onBookmarkTap() =>
            ref.read(bookmarkedArticlesProvider.notifier).toggle(article);
        return NezStaggeredListItem(
          index: index,
          child: _SearchResultCard(
            article: article,
            isBookmarked: isBookmarked,
            onBookmarkTap: onBookmarkTap,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => StandaloneExploreArticleScreen(
                    article: article,
                    isBookmarked: isBookmarked,
                    onBookmarkTap: onBookmarkTap,
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

// ── Search Result Card ─────────────────────────────────────────────────────────

class _SearchResultCard extends StatelessWidget {
  const _SearchResultCard({
    required this.article,
    required this.isBookmarked,
    required this.onBookmarkTap,
    required this.onTap,
  });

  final ApiArticle article;
  final bool isBookmarked;
  final VoidCallback onBookmarkTap;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: context.colors.card,
          border: Border.all(color: context.colors.strokeLight, width: 1.5),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: context.colors.ink.withValues(alpha: 0.05),
              offset: Offset(0, 4),
              blurRadius: 12,
            ),
          ],
        ),
        padding: EdgeInsets.all(18),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Left accent bar
            Container(
              width: 3.5,
              height: 60,
              decoration: BoxDecoration(
                color: context.colors.ink,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (article.category != null &&
                      article.category!.isNotEmpty)
                    Padding(
                      padding: EdgeInsets.only(bottom: 8),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: context.colors.yellow,
                          borderRadius: BorderRadius.circular(40),
                          border: Border.all(
                              color: context.colors.strokeInk, width: 1.5),
                        ),
                        child: Text(
                          article.category!.toUpperCase(),
                          style: NezTextStyle.chipLabel(fontSize: 9),
                        ),
                      ),
                    ),
                  Text(
                    article.title,
                    style: NezTextStyle.displayLarge(fontSize: 15),
                    softWrap: true,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 8),
                  Row(
                    children: [
                      Text(
                        article.timeAgo,
                        style: NezTextStyle.bodySmall(fontSize: 12),
                      ),
                      SizedBox(width: 8),
                      Container(
                          width: 3,
                          height: 3,
                          decoration: BoxDecoration(
                              color: context.colors.muted,
                              shape: BoxShape.circle)),
                      SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          article.source ?? '',
                          style: NezTextStyle.bodySmall(fontSize: 12),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(width: 12),
            // Bookmark button
            GestureDetector(
              onTap: onBookmarkTap,
              behavior: HitTestBehavior.opaque,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: isBookmarked ? context.colors.ink : context.colors.canvas,
                  border: Border.all(
                      color: context.colors.strokeLight, width: 1.5),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Icon(
                    isBookmarked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                    size: 18,
                    color: isBookmarked ? context.colors.yellow : context.colors.ink,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Recent Tile ────────────────────────────────────────────────────────────────

class _RecentTile extends StatelessWidget {
  const _RecentTile({
    required this.text,
    required this.onTap,
    required this.onDismiss,
  });

  final String text;
  final VoidCallback onTap;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        child: Row(
          children: [
            Image.asset(
              'assets/images/clock.png',
              width: 16,
              height: 16,
              color: context.colors.muted,
              fit: BoxFit.contain,
            ),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                text,
                style: NezTextStyle.body(fontSize: 14),
              ),
            ),
            GestureDetector(
              onTap: onDismiss,
              behavior: HitTestBehavior.opaque,
              child: Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: context.colors.canvas,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                      color: context.colors.strokeLight, width: 1.5),
                ),
                child: Center(
                  child: Icon(Icons.close_rounded,
                      size: 13, color: context.colors.muted),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Topic Chip ─────────────────────────────────────────────────────────────────

class _TopicChip extends StatelessWidget {
  const _TopicChip({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding:
            EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: context.colors.card,
          border: Border.all(color: context.colors.strokeLight, width: 1.5),
          borderRadius: BorderRadius.circular(40),
          boxShadow: [
            BoxShadow(
              color: context.colors.ink.withValues(alpha: 0.04),
              offset: Offset(0, 2),
              blurRadius: 8,
            ),
          ],
        ),
        child: Text(
          label.toUpperCase(),
          style: NezTextStyle.chipLabel(fontSize: 11),
        ),
      ),
    );
  }
}

// ── Search Empty Results ───────────────────────────────────────────────────────

class SearchEmptyResults extends StatelessWidget {
  const SearchEmptyResults({required this.query, super.key});

  final String query;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: context.colors.card,
                shape: BoxShape.circle,
                border:
                    Border.all(color: context.colors.strokeLight, width: 1.5),
              ),
              child: Center(
                child: Image.asset(
                  'assets/images/search.png',
                  width: 30,
                  height: 30,
                  color: context.colors.muted,
                  fit: BoxFit.contain,
                ),
              ),
            ),
            SizedBox(height: 16),
            Text('No results for',
                style: NezTextStyle.subtitle(fontSize: 14)),
            SizedBox(height: 4),
            Text(
              '"$query"',
              textAlign: TextAlign.center,
              style: NezTextStyle.displayLarge(fontSize: 22),
            ),
            SizedBox(height: 12),
            Text(
              'Try a different keyword\nor browse trending topics.',
              textAlign: TextAlign.center,
              style: NezTextStyle.subtitle(),
            ),
          ],
        ),
      ),
    );
  }
}
