import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../data/youtube_api_service.dart';
import '../domain/youtube_video.dart';

String get _youtubeApiKey => dotenv.env['YOUTUBE_API_KEY'] ?? 'AIzaSyBmQDkeb1KFrBgRGAqBGdT_ldy5Z4zk4pg';

/// Provider for YouTube API service
final youtubeApiServiceProvider = Provider<YouTubeApiService>((ref) {
  return YouTubeApiService(apiKey: _youtubeApiKey);
});

/// Provider for searching YouTube videos
final youtubeSearchProvider = FutureProvider.family<Map<String, dynamic>, String>(
  (ref, query) async {
    final service = ref.watch(youtubeApiServiceProvider);
    return await service.searchVideos(query: query, maxResults: 20);
  },
);

/// Provider for getting video details
final videoDetailsProvider = FutureProvider.family<List<YouTubeVideo>, String>(
  (ref, videoId) async {
    final service = ref.watch(youtubeApiServiceProvider);
    return await service.getVideoDetails(videoId);
  },
);

/// Provider for trending videos
final trendingVideosProvider = FutureProvider.family<List<YouTubeVideo>, String>(
  (ref, regionCode) async {
    final service = ref.watch(youtubeApiServiceProvider);
    return await service.getTrendingVideos(regionCode: regionCode, maxResults: 20);
  },
);

/// Provider for channel videos
final channelVideosProvider = FutureProvider.family<Map<String, dynamic>, String>(
  (ref, channelId) async {
    final service = ref.watch(youtubeApiServiceProvider);
    return await service.getChannelVideos(channelId: channelId, maxResults: 20);
  },
);

/// Provider for related videos
final relatedVideosProvider = FutureProvider.family<List<YouTubeVideo>, String>(
  (ref, videoId) async {
    final service = ref.watch(youtubeApiServiceProvider);
    return await service.getRelatedVideos(videoId: videoId);
  },
);

/// State notifier for managing video search with pagination
class VideoSearchNotifier extends StateNotifier<AsyncValue<List<YouTubeVideo>>> {
  VideoSearchNotifier(this.service) : super(AsyncValue.data([]));

  final YouTubeApiService service;
  String? _nextPageToken;
  String _currentQuery = '';

  Future<void> search(String query, {bool refresh = false}) async {
    if (refresh) {
      _nextPageToken = null;
      _currentQuery = query;
      state = AsyncValue.loading();
    } else if (query != _currentQuery) {
      _nextPageToken = null;
      _currentQuery = query;
      state = AsyncValue.loading();
    }

    try {
      final result = await service.searchVideos(
        query: query,
        maxResults: 20,
        pageToken: _nextPageToken,
      );

      _nextPageToken = result['nextPageToken'];
      final newVideos = result['videos'] as List<YouTubeVideo>;

      state = state.when(
        data: (existingVideos) {
          if (refresh || query != _currentQuery) {
            return AsyncValue.data(newVideos);
          }
          return AsyncValue.data([...existingVideos, ...newVideos]);
        },
        loading: () => AsyncValue.data(newVideos),
        error: (_, _) => AsyncValue.data(newVideos),
      );
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  bool get hasMore => _nextPageToken != null;

  void clear() {
    state = AsyncValue.data([]);
    _nextPageToken = null;
    _currentQuery = '';
  }
}

final videoSearchNotifierProvider =
    StateNotifierProvider<VideoSearchNotifier, AsyncValue<List<YouTubeVideo>>>(
  (ref) {
    final service = ref.watch(youtubeApiServiceProvider);
    return VideoSearchNotifier(service);
  },
);

/// Provider for a curated feed of videos from specific news/editorial channels
final curatedNewsFeedProvider = FutureProvider<List<YouTubeVideo>>((ref) async {
  final service = ref.watch(youtubeApiServiceProvider);
  final channelIds = [
    'UCz8QaiQxApLq8sLNcszYyJw', // Firstpost
    'UC_gUM8rL-Lrg6O3adPW9K1g', // WION
    'UChWtJey46brNr7qHQpN6KLQ', // WIRE
  ];
  
  final futures = channelIds.map((id) => service.getChannelVideos(
    channelId: id,
    maxResults: 4,
  ));
  
  final results = await Future.wait(futures);
  List<YouTubeVideo> allSnippetVideos = [];
  
  for (var result in results) {
    if (result.containsKey('videos')) {
      allSnippetVideos.addAll(result['videos'] as List<YouTubeVideo>);
    }
  }
  
  if (allSnippetVideos.isEmpty) return [];

  final videoIds = allSnippetVideos.map((v) => v.id).toList();
  try {
    final detailedVideos = await service.getVideoDetails(videoIds);
    detailedVideos.sort((a, b) => b.publishedAt.compareTo(a.publishedAt));
    return detailedVideos;
  } catch (e) {
    allSnippetVideos.sort((a, b) => b.publishedAt.compareTo(a.publishedAt));
    return allSnippetVideos;
  }
});

/// Provider for a curated feed of News Shorts
final newsShortsProvider = FutureProvider<List<YouTubeVideo>>((ref) async {
  final service = ref.watch(youtubeApiServiceProvider);
  final channelIds = [
    'UCz8QaiQxApLq8sLNcszYyJw', // Firstpost
    'UC_gUM8rL-Lrg6O3adPW9K1g', // WION
    'UChWtJey46brNr7qHQpN6KLQ', // WIRE
  ];
  
  final futures = channelIds.map((id) => service.getChannelVideos(
    channelId: id,
    maxResults: 4,
    videoDuration: 'short',
    query: '#shorts',
  ));
  
  final results = await Future.wait(futures);
  List<YouTubeVideo> allSnippetVideos = [];
  
  for (var result in results) {
    if (result.containsKey('videos')) {
      allSnippetVideos.addAll(result['videos'] as List<YouTubeVideo>);
    }
  }
  
  if (allSnippetVideos.isEmpty) return [];
  
  try {
    final detailedVideos = await service.getVideoDetails(allSnippetVideos.map((v) => v.id).toList());
    detailedVideos.sort((a, b) => b.publishedAt.compareTo(a.publishedAt));
    return detailedVideos;
  } catch (_) {
    allSnippetVideos.sort((a, b) => b.publishedAt.compareTo(a.publishedAt));
    return allSnippetVideos;
  }
});
