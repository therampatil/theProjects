import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/followed_stories_provider.dart';
import '../../../../core/theme/nez_colors.dart';
import '../../../../core/theme/nez_typography.dart';
import '../../../../shared/widgets/nez_page_header.dart';

class FollowedNewsHeader extends StatelessWidget {
  const FollowedNewsHeader({
    required this.totalUnread,
    required this.followedStoriesAsync,
    super.key,
  });

  final int totalUnread;
  final AsyncValue<List<FollowedStory>> followedStoriesAsync;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 24),
          child: NezPageHeader(
            eyebrow: 'UPDATES',
            title: 'Following',
          ),
        ),
        if (totalUnread > 0)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: context.colors.coral,
                    borderRadius: BorderRadius.circular(40),
                    border: Border.all(color: context.colors.strokeInk, width: 1.5),
                  ),
                  child: Text(
                    '$totalUnread new',
                    style: NezTextStyle.chipLabel(
                      fontSize: 11,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        SizedBox(height: 4),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 24),
          child: followedStoriesAsync.when(
            loading: () => SizedBox.shrink(),
            error: (_, _) => SizedBox.shrink(),
            data: (stories) => Text(
              '${stories.length} ${stories.length == 1 ? 'story' : 'stories'} tracked · $totalUnread new ${totalUnread == 1 ? 'update' : 'updates'}',
              style: NezTextStyle.subtitle(fontSize: 13),
            ),
          ),
        ),
      ],
    );
  }
}

enum FollowedNewsViewMode { following, updates }

class FollowedNewsViewSwitcher extends StatelessWidget {
  const FollowedNewsViewSwitcher({
    required this.mode,
    required this.onModeChanged,
    super.key,
  });

  final FollowedNewsViewMode mode;
  final ValueChanged<FollowedNewsViewMode> onModeChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        padding: EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: context.colors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: context.colors.strokeLight, width: 1.5),
        ),
        child: Row(
          children: [
            Expanded(
              child: _SwitcherButton(
                label: 'Following',
                isActive: mode == FollowedNewsViewMode.following,
                onTap: () => onModeChanged(FollowedNewsViewMode.following),
              ),
            ),
            SizedBox(width: 6),
            Expanded(
              child: _SwitcherButton(
                label: 'Updates',
                isActive: mode == FollowedNewsViewMode.updates,
                onTap: () => onModeChanged(FollowedNewsViewMode.updates),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SwitcherButton extends StatelessWidget {
  const _SwitcherButton({
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  final String label;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: EdgeInsets.symmetric(vertical: 11),
        decoration: BoxDecoration(
          color: isActive ? context.colors.ink : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: context.colors.ink.withValues(alpha: 0.12),
                    blurRadius: 8,
                    offset: Offset(0, 2),
                  ),
                ]
              : [],
        ),
        child: Center(
          child: Text(
            label,
            style: NezTextStyle.chipLabel(
              fontSize: 13,
              color: isActive ? context.colors.yellow : context.colors.muted,
            ),
          ),
        ),
      ),
    );
  }
}

class FollowedNewsErrorState extends StatelessWidget {
  const FollowedNewsErrorState({required this.onRetry, super.key});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.wifi_off_rounded,
              size: 48,
              color: context.colors.muted.withValues(alpha: 0.5),
            ),
            SizedBox(height: 16),
            Text(
              'Failed to load followed news',
              style: NezTextStyle.displayLarge(fontSize: 20),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 12),
            GestureDetector(
              onTap: onRetry,
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: context.colors.ink,
                  borderRadius: BorderRadius.circular(40),
                  border: Border.all(color: context.colors.strokeInk, width: 1.5),
                ),
                child: Text(
                  'Retry',
                  style: NezTextStyle.button(fontSize: 13),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class FollowedNewsEmptyState extends StatelessWidget {
  const FollowedNewsEmptyState({super.key});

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
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: context.colors.card,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: context.colors.strokeLight, width: 1.5),
                    boxShadow: [
                      BoxShadow(
                        color: context.colors.ink.withValues(alpha: 0.06),
                        blurRadius: 0,
                        offset: Offset(4, 4),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.bookmarks_outlined,
                    size: 32,
                    color: context.colors.muted,
                  ),
                ),
                SizedBox(height: 20),
                Text(
                  'No followed stories yet',
                  textAlign: TextAlign.center,
                  style: NezTextStyle.displayLarge(fontSize: 22),
                ),
                SizedBox(height: 10),
                Text(
                  'Tap "Follow News" on any article to track updates about that story. You\'ll see all updates here.',
                  textAlign: TextAlign.center,
                  style: NezTextStyle.subtitle(fontSize: 14),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class FollowedNewsNoUpdatesState extends StatelessWidget {
  const FollowedNewsNoUpdatesState({required this.trackedStories, super.key});

  final int trackedStories;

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
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: context.colors.card,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: context.colors.strokeLight, width: 1.5),
                    boxShadow: [
                      BoxShadow(
                        color: context.colors.ink.withValues(alpha: 0.06),
                        blurRadius: 0,
                        offset: Offset(4, 4),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.update_rounded,
                    size: 32,
                    color: context.colors.muted,
                  ),
                ),
                SizedBox(height: 20),
                Text(
                  'No new updates yet',
                  textAlign: TextAlign.center,
                  style: NezTextStyle.displayLarge(fontSize: 22),
                ),
                SizedBox(height: 10),
                Text(
                  '$trackedStories ${trackedStories == 1 ? 'story is' : 'stories are'} being tracked. New developments will appear here automatically.',
                  textAlign: TextAlign.center,
                  style: NezTextStyle.subtitle(fontSize: 14),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class FollowedStoriesListState extends StatelessWidget {
  const FollowedStoriesListState({
    required this.stories,
    required this.onRefresh,
    required this.onStoryTap,
    super.key,
  });

  final List<FollowedStory> stories;
  final Future<void> Function() onRefresh;
  final void Function(FollowedStory) onStoryTap;

  String _formatDate(DateTime date) {
    final local = date.toLocal();
    final mm = local.month.toString().padLeft(2, '0');
    final dd = local.day.toString().padLeft(2, '0');
    return '$mm/$dd/${local.year}';
  }

  @override
  Widget build(BuildContext context) {
    if (stories.isEmpty) {
      return FollowedNewsEmptyState();
    }

    return RefreshIndicator(
      color: context.colors.ink,
      backgroundColor: context.colors.card,
      strokeWidth: 2,
      onRefresh: onRefresh,
      child: ListView.separated(
        physics: AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: EdgeInsets.fromLTRB(24, 0, 24, 28),
        itemCount: stories.length,
        separatorBuilder: (_, _) => SizedBox(height: 12),
        itemBuilder: (context, index) {
          final story = stories[index];
          return Material(
            color: context.colors.card,
            borderRadius: BorderRadius.circular(20),
            child: InkWell(
              onTap: () => onStoryTap(story),
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: EdgeInsets.fromLTRB(18, 16, 18, 16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: context.colors.strokeLight, width: 1.5),
                  boxShadow: [
                    BoxShadow(
                      color: context.colors.ink.withValues(alpha: 0.06),
                      blurRadius: 0,
                      offset: Offset(4, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            story.storyTitle,
                            style: NezTextStyle.displayLarge(fontSize: 16)
                                .copyWith(height: 1.3),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (story.unreadCount > 0) ...[
                          SizedBox(width: 10),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: context.colors.coral,
                              borderRadius: BorderRadius.circular(40),
                              border: Border.all(
                                color: context.colors.strokeInk,
                                width: 1.5,
                              ),
                            ),
                            child: Text(
                              '${story.unreadCount} new',
                              style: NezTextStyle.chipLabel(
                                fontSize: 10,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    SizedBox(height: 8),
                    Text(
                      '${story.updates.length} ${story.updates.length == 1 ? 'update' : 'updates'} · Tracking since ${_formatDate(story.createdAt)}',
                      style: NezTextStyle.subtitle(fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class FollowedNewsProgressRail extends StatelessWidget {
  const FollowedNewsProgressRail({
    required this.articlesLength,
    required this.currentArticleIndex,
    super.key,
  });

  final int articlesLength;
  final int currentArticleIndex;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 24,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(
            articlesLength > 12 ? 12 : articlesLength,
            (i) {
              final isActive =
                  i == currentArticleIndex || (i == 11 && currentArticleIndex >= 11);
              return AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: EdgeInsets.symmetric(vertical: 3),
                width: 6,
                height: isActive ? 22 : 6,
                decoration: BoxDecoration(
                  color: isActive
                      ? context.colors.ink
                      : context.colors.muted.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(3),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class FollowedNewsCaughtUpBanner extends StatelessWidget {
  const FollowedNewsCaughtUpBanner({required this.visible, super.key});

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
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: context.colors.ink.withValues(alpha: 0.06),
                    blurRadius: 0,
                    offset: Offset(3, 3),
                  ),
                ],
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
                      'You\'re all caught up!',
                      style: NezTextStyle.body(fontSize: 14),
                    ),
                  ),
                ],
              ),
            )
          : SizedBox.shrink(),
    );
  }
}
