import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/nez_colors.dart';
import '../../../core/theme/nez_typography.dart';
import '../../../shared/widgets/nez_top_bar.dart';
import '../data/youtube_providers.dart';
import '../domain/youtube_video.dart';
import 'youtube_widgets.dart';

/// Example screen demonstrating YouTube API integration
class YouTubeExploreScreen extends ConsumerStatefulWidget {
  const YouTubeExploreScreen({super.key});

  @override
  ConsumerState<YouTubeExploreScreen> createState() => _YouTubeExploreScreenState();
}

class _YouTubeExploreScreenState extends ConsumerState<YouTubeExploreScreen> {
  int _selectedTab = 0; // 0 = Trending, 1 = Search

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.canvas,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            NezTopBar(showNotificationBadge: false),
            SizedBox(height: 12),
            // Tab selector
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24),
              child: Container(
                height: 44,
                decoration: BoxDecoration(
                  color: context.colors.card,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: context.colors.strokeLight, width: 1.5),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _selectedTab = 0),
                        child: Container(
                          decoration: BoxDecoration(
                            color: _selectedTab == 0
                                ? context.colors.ink
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            'Trending',
                            style: NezTextStyle.chipLabel().copyWith(
                              color: _selectedTab == 0
                                  ? context.colors.canvas
                                  : context.colors.ink,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _selectedTab = 1),
                        child: Container(
                          decoration: BoxDecoration(
                            color: _selectedTab == 1
                                ? context.colors.ink
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            'Search',
                            style: NezTextStyle.chipLabel().copyWith(
                              color: _selectedTab == 1
                                  ? context.colors.canvas
                                  : context.colors.ink,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 16),
            // Content
            Expanded(
              child: _selectedTab == 0
                  ? TrendingVideosTab()
                  : SearchVideosTab(),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tab showing trending videos
class TrendingVideosTab extends ConsumerWidget {
  const TrendingVideosTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trendingAsync = ref.watch(trendingVideosProvider('IN'));

    return trendingAsync.when(
      loading: () => Center(
        child: CircularProgressIndicator(
          color: context.colors.ink,
          strokeWidth: 2,
        ),
      ),
      error: (error, _) => Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.error_outline,
                size: 48,
                color: context.colors.muted,
              ),
              SizedBox(height: 16),
              Text(
                'Failed to load trending videos',
                style: NezTextStyle.displayMedium(),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 8),
              Text(
                error.toString(),
                style: NezTextStyle.bodySmall().copyWith(
                  color: context.colors.muted,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => ref.invalidate(trendingVideosProvider),
                style: ElevatedButton.styleFrom(
                  backgroundColor: context.colors.ink,
                  foregroundColor: context.colors.canvas,
                ),
                child: Text('Retry'),
              ),
            ],
          ),
        ),
      ),
      data: (videos) {
        if (videos.isEmpty) {
          return Center(
            child: Text(
              'No trending videos available',
              style: NezTextStyle.body().copyWith(
                color: context.colors.muted,
              ),
            ),
          );
        }

        return YouTubeVideoList(
          videos: videos,
          onVideoTap: (video) {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => YouTubeVideoDetailScreen(video: video),
              ),
            );
          },
        );
      },
    );
  }
}

/// Tab for searching videos
class SearchVideosTab extends ConsumerStatefulWidget {
  const SearchVideosTab({super.key});

  @override
  ConsumerState<SearchVideosTab> createState() => _SearchVideosTabState();
}

class _SearchVideosTabState extends ConsumerState<SearchVideosTab> {
  String _currentQuery = '';

  void _onSearch(String query) {
    setState(() => _currentQuery = query);
    ref.read(videoSearchNotifierProvider.notifier).search(query, refresh: true);
  }

  @override
  Widget build(BuildContext context) {
    final searchState = ref.watch(videoSearchNotifierProvider);

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 24),
          child: YouTubeSearchBar(onSearch: _onSearch),
        ),
        SizedBox(height: 16),
        Expanded(
          child: searchState.when(
            loading: () => Center(
              child: CircularProgressIndicator(
                color: context.colors.ink,
                strokeWidth: 2,
              ),
            ),
            error: (error, _) => Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.error_outline,
                      size: 48,
                      color: context.colors.muted,
                    ),
                    SizedBox(height: 16),
                    Text(
                      'Search failed',
                      style: NezTextStyle.displayMedium(),
                    ),
                    SizedBox(height: 8),
                    Text(
                      error.toString(),
                      style: NezTextStyle.bodySmall().copyWith(
                        color: context.colors.muted,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
            data: (videos) {
              if (videos.isEmpty && _currentQuery.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.search,
                        size: 64,
                        color: context.colors.muted,
                      ),
                      SizedBox(height: 16),
                      Text(
                        'Search for videos',
                        style: NezTextStyle.displayMedium(),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Enter a search term above',
                        style: NezTextStyle.subtitle().copyWith(
                          color: context.colors.muted,
                        ),
                      ),
                    ],
                  ),
                );
              }

              if (videos.isEmpty) {
                return Center(
                  child: Text(
                    'No results found for "$_currentQuery"',
                    style: NezTextStyle.body().copyWith(
                      color: context.colors.muted,
                    ),
                  ),
                );
              }

              return YouTubeVideoList(
                videos: videos,
                onVideoTap: (video) {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => YouTubeVideoDetailScreen(video: video),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

/// Detail screen for viewing a YouTube video
class YouTubeVideoDetailScreen extends StatelessWidget {
  const YouTubeVideoDetailScreen({
    super.key,
    required this.video,
  });

  final YouTubeVideo video;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.canvas,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Video player
            YouTubeVideoPlayer(videoId: video.id, autoPlay: true),
            // Video info
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      video.title,
                      style: NezTextStyle.displayMedium(),
                    ),
                    SizedBox(height: 12),
                    Row(
                      children: [
                        if (video.viewCount != null)
                          Text(
                            '${video.viewCount} views',
                            style: NezTextStyle.subtitle().copyWith(
                              color: context.colors.muted,
                            ),
                          ),
                        if (video.likeCount != null) ...[
                          SizedBox(width: 16),
                          Icon(
                            Icons.thumb_up_outlined,
                            size: 16,
                            color: context.colors.muted,
                          ),
                          SizedBox(width: 4),
                          Text(
                            '${video.likeCount}',
                            style: NezTextStyle.subtitle().copyWith(
                              color: context.colors.muted,
                            ),
                          ),
                        ],
                      ],
                    ),
                    SizedBox(height: 16),
                    Container(
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: context.colors.card,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: context.colors.strokeLight, width: 1),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: context.colors.strokeLight,
                            child: Icon(Icons.person, color: context.colors.ink),
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              video.channelTitle,
                              style: NezTextStyle.body().copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 16),
                    Text(
                      'Description',
                      style: NezTextStyle.displayMedium(),
                    ),
                    SizedBox(height: 8),
                    Text(
                      video.description.isNotEmpty
                          ? video.description
                          : 'No description available',
                      style: NezTextStyle.subtitle().copyWith(
                        color: context.colors.muted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
