import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../domain/youtube_video.dart';

/// Service for interacting with YouTube Data API v3
class YouTubeApiService {
  YouTubeApiService({required this.apiKey});

  final String apiKey;
  static const String _baseUrl = 'https://www.googleapis.com/youtube/v3';

  /// Search for videos based on a query
  /// 
  /// [query] - Search term
  /// [maxResults] - Maximum number of results (default: 10, max: 50)
  /// [order] - Sort order (date, rating, relevance, title, viewCount)
  /// [pageToken] - Token for pagination
  Future<Map<String, dynamic>> searchVideos({
    required String query,
    int maxResults = 10,
    String order = 'relevance',
    String? pageToken,
    String? regionCode,
    String? videoDuration,
  }) async {
    final params = {
      'part': 'snippet',
      'q': query,
      'type': 'video',
      'maxResults': maxResults.toString(),
      'order': order,
      'key': apiKey,
      'pageToken': ?pageToken,
      'regionCode': ?regionCode,
      'videoDuration': ?videoDuration,
    };

    final uri = Uri.parse('$_baseUrl/search').replace(queryParameters: params);
    final response = await http.get(uri);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final videos = (data['items'] as List)
          .map((item) => YouTubeVideo.fromJson(item))
          .toList();

      return {
        'videos': videos,
        'nextPageToken': data['nextPageToken'],
        'prevPageToken': data['prevPageToken'],
        'totalResults': data['pageInfo']['totalResults'],
      };
    } else {
      throw Exception('Failed to search videos: ${response.statusCode} - ${response.body}');
    }
  }

  /// Get video details by ID(s)
  /// 
  /// [videoIds] - List of video IDs or single video ID string
  Future<List<YouTubeVideo>> getVideoDetails(dynamic videoIds) async {
    final ids = videoIds is List ? videoIds.join(',') : videoIds.toString();
    
    final params = {
      'part': 'snippet,contentDetails,statistics',
      'id': ids,
      'key': apiKey,
    };

    final uri = Uri.parse('$_baseUrl/videos').replace(queryParameters: params);
    final response = await http.get(uri);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return (data['items'] as List)
          .map((item) => YouTubeVideo.fromJson(item))
          .toList();
    } else {
      throw Exception('Failed to get video details: ${response.statusCode}');
    }
  }

  /// Get videos from a specific channel
  /// 
  /// [channelId] - YouTube channel ID
  /// [maxResults] - Maximum number of results
  /// [order] - Sort order
  Future<Map<String, dynamic>> getChannelVideos({
    required String channelId,
    int maxResults = 10,
    String order = 'date',
    String? pageToken,
    String? videoDuration,
    String? query,
  }) async {
    final params = {
      'part': 'snippet',
      'channelId': channelId,
      'type': 'video',
      'maxResults': maxResults.toString(),
      'order': order,
      'key': apiKey,
      'pageToken': ?pageToken,
      'videoDuration': ?videoDuration,
      'q': ?query,
    };

    final uri = Uri.parse('$_baseUrl/search').replace(queryParameters: params);
    final response = await http.get(uri);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final videos = (data['items'] as List)
          .map((item) => YouTubeVideo.fromJson(item))
          .toList();

      return {
        'videos': videos,
        'nextPageToken': data['nextPageToken'],
        'prevPageToken': data['prevPageToken'],
      };
    } else {
      debugPrint('YouTube API Error: ${response.statusCode} - ${response.body}');
      throw Exception('Failed to get channel videos: ${response.statusCode}');
    }
  }

  /// Get trending videos by category
  /// 
  /// [categoryId] - YouTube category ID (optional)
  /// [regionCode] - Two-letter country code (e.g., 'US', 'IN')
  /// [maxResults] - Maximum number of results
  Future<List<YouTubeVideo>> getTrendingVideos({
    String? categoryId,
    String regionCode = 'US',
    int maxResults = 10,
  }) async {
    final params = {
      'part': 'snippet,contentDetails,statistics',
      'chart': 'mostPopular',
      'regionCode': regionCode,
      'maxResults': maxResults.toString(),
      'key': apiKey,
      'videoCategoryId': ?categoryId,
    };

    final uri = Uri.parse('$_baseUrl/videos').replace(queryParameters: params);
    final response = await http.get(uri);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return (data['items'] as List)
          .map((item) => YouTubeVideo.fromJson(item))
          .toList();
    } else {
      throw Exception('Failed to get trending videos: ${response.statusCode}');
    }
  }

  /// Get related videos for a specific video
  /// 
  /// [videoId] - YouTube video ID
  /// [maxResults] - Maximum number of results
  Future<List<YouTubeVideo>> getRelatedVideos({
    required String videoId,
    int maxResults = 10,
  }) async {
    final params = {
      'part': 'snippet',
      'relatedToVideoId': videoId,
      'type': 'video',
      'maxResults': maxResults.toString(),
      'key': apiKey,
    };

    final uri = Uri.parse('$_baseUrl/search').replace(queryParameters: params);
    final response = await http.get(uri);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return (data['items'] as List)
          .map((item) => YouTubeVideo.fromJson(item))
          .toList();
    } else {
      throw Exception('Failed to get related videos: ${response.statusCode}');
    }
  }
}
