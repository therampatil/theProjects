import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'presentation/youtube_explore_screen.dart';
import 'data/youtube_providers.dart';
import 'presentation/youtube_widgets.dart';
import 'domain/youtube_video.dart';

/// Example: How to add YouTube to your existing app
/// 
/// This file demonstrates various ways to integrate YouTube functionality
/// into your Nez app.

// ==========================================
// Example 1: Add YouTube tab to main shell
// ==========================================

class ExampleAddYouTubeTab extends ConsumerWidget {
  const ExampleAddYouTubeTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return YouTubeExploreScreen();
  }
}

// ==========================================
// Example 2: Embed YouTube search in a screen
// ==========================================

class ExampleEmbedSearch extends ConsumerWidget {
  const ExampleEmbedSearch({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final searchAsync = ref.watch(youtubeSearchProvider('news india'));

    return Scaffold(
      appBar: AppBar(title: Text('YouTube News')),
      body: searchAsync.when(
        loading: () => Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err')),
        data: (result) {
          final videos = result['videos'] as List<YouTubeVideo>;
          return YouTubeVideoList(
            videos: videos,
            onVideoTap: (video) {
              // Handle video tap
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => VideoPlayerPage(videoId: video.id),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

// ==========================================
// Example 3: Simple video player page
// ==========================================

class VideoPlayerPage extends StatelessWidget {
  const VideoPlayerPage({super.key, required this.videoId});

  final String videoId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Video Player')),
      body: Column(
        children: [
          YouTubeVideoPlayer(
            videoId: videoId,
            autoPlay: true,
          ),
          Expanded(
            child: Center(
              child: Text('Video content area'),
            ),
          ),
        ],
      ),
    );
  }
}

// ==========================================
// Example 4: Custom video search widget
// ==========================================

class CustomSearchWidget extends ConsumerStatefulWidget {
  const CustomSearchWidget({super.key});

  @override
  ConsumerState<CustomSearchWidget> createState() => _CustomSearchWidgetState();
}

class _CustomSearchWidgetState extends ConsumerState<CustomSearchWidget> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _performSearch() {
    final query = _searchController.text.trim();
    if (query.isNotEmpty) {
      ref.read(videoSearchNotifierProvider.notifier).search(query, refresh: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final searchState = ref.watch(videoSearchNotifierProvider);

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.all(16),
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Search videos...',
              suffixIcon: IconButton(
                icon: Icon(Icons.search),
                onPressed: _performSearch,
              ),
            ),
            onSubmitted: (_) => _performSearch(),
          ),
        ),
        Expanded(
          child: searchState.when(
            loading: () => Center(child: CircularProgressIndicator()),
            error: (err, _) => Center(child: Text('Error: $err')),
            data: (videos) {
              if (videos.isEmpty) {
                return Center(child: Text('No results'));
              }
              return ListView.builder(
                itemCount: videos.length,
                itemBuilder: (context, index) {
                  return YouTubeVideoCard(video: videos[index]);
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

// ==========================================
// Example 5: Trending videos widget
// ==========================================

class TrendingVideosWidget extends ConsumerWidget {
  const TrendingVideosWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Change 'IN' to your region code (US, GB, etc.)
    final trendingAsync = ref.watch(trendingVideosProvider('IN'));

    return trendingAsync.when(
      loading: () => Center(child: CircularProgressIndicator()),
      error: (err, _) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Failed to load: $err'),
            ElevatedButton(
              onPressed: () => ref.invalidate(trendingVideosProvider),
              child: Text('Retry'),
            ),
          ],
        ),
      ),
      data: (videos) => YouTubeVideoList(videos: videos),
    );
  }
}

// ==========================================
// Example 6: Get video details by ID
// ==========================================

class VideoDetailsExample extends ConsumerWidget {
  const VideoDetailsExample({super.key, required this.videoId});

  final String videoId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailsAsync = ref.watch(videoDetailsProvider(videoId));

    return detailsAsync.when(
      loading: () => CircularProgressIndicator(),
      error: (err, _) => Text('Error: $err'),
      data: (videos) {
        if (videos.isEmpty) return Text('Video not found');
        
        final video = videos.first;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Title: ${video.title}'),
            Text('Channel: ${video.channelTitle}'),
            Text('Views: ${video.viewCount ?? 'N/A'}'),
            Text('Likes: ${video.likeCount ?? 'N/A'}'),
          ],
        );
      },
    );
  }
}

// ==========================================
// Example 7: Integration with existing news feed
// ==========================================

/// This shows how you might integrate YouTube videos
/// alongside your existing news articles
class NewsWithYouTubeFeed extends ConsumerWidget {
  const NewsWithYouTubeFeed({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Search for news-related videos
    final youtubeNews = ref.watch(youtubeSearchProvider('india news today'));

    return youtubeNews.when(
      loading: () => SizedBox.shrink(),
      error: (_, _) => SizedBox.shrink(),
      data: (result) {
        final videos = result['videos'] as List<YouTubeVideo>;
        
        if (videos.isEmpty) return SizedBox.shrink();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Related Videos',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            SizedBox(
              height: 200,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.symmetric(horizontal: 16),
                itemCount: videos.length,
                itemBuilder: (context, index) {
                  final video = videos[index];
                  return Container(
                    width: 300,
                    margin: EdgeInsets.only(right: 12),
                    child: YouTubeVideoCard(video: video),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

// ==========================================
// Example 8: How to use in main_shell.dart
// ==========================================

/// Add this to your main_shell.dart tabs:
/// 
/// ```dart
/// // In your tabs list
/// YouTubeExploreScreen(), // Add YouTube as a new tab
/// ```
/// 
/// Or integrate into existing explore screen:
/// 
/// ```dart
/// // In explore_screen.dart, add a new category
/// if (_selectedCategory == 'Videos') ...[
///   Expanded(
///     child: Consumer(
///       builder: (context, ref, _) {
///         final videos = ref.watch(trendingVideosProvider('IN'));
///         return videos.when(
///           loading: () => CircularProgressIndicator(),
///           error: (e, _) => Text('Error: $e'),
///           data: (videos) => YouTubeVideoList(videos: videos),
///         );
///       },
///     ),
///   ),
/// ],
/// ```
