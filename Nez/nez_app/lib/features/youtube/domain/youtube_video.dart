import 'package:equatable/equatable.dart';

/// Represents a YouTube video with essential metadata
class YouTubeVideo extends Equatable {
  const YouTubeVideo({
    required this.id,
    required this.title,
    required this.description,
    required this.channelTitle,
    required this.channelId,
    required this.thumbnailUrl,
    required this.publishedAt,
    this.viewCount,
    this.likeCount,
    this.commentCount,
    this.duration,
  });

  final String id;
  final String title;
  final String description;
  final String channelTitle;
  final String channelId;
  final String thumbnailUrl;
  final DateTime publishedAt;
  final int? viewCount;
  final int? likeCount;
  final int? commentCount;
  final String? duration;

  factory YouTubeVideo.fromJson(Map<String, dynamic> json) {
    final snippet = json['snippet'] as Map<String, dynamic>? ?? {};
    final statistics = json['statistics'] as Map<String, dynamic>?;
    final contentDetails = json['contentDetails'] as Map<String, dynamic>?;
    
    final thumbnails = snippet['thumbnails'] as Map<String, dynamic>? ?? {};
    final thumbnail = (thumbnails['high'] ?? thumbnails['medium'] ?? thumbnails['default']) as Map<String, dynamic>? ?? {};

    return YouTubeVideo(
      id: json['id'] is String ? json['id'] : (json['id'] as Map<String, dynamic>?)?['videoId'] ?? '',
      title: snippet['title'] ?? '',
      description: snippet['description'] ?? '',
      channelTitle: snippet['channelTitle'] ?? '',
      channelId: snippet['channelId'] ?? '',
      thumbnailUrl: thumbnail['url'] ?? '',
      publishedAt: DateTime.tryParse(snippet['publishedAt'] ?? '') ?? DateTime.now(),
      viewCount: statistics != null ? int.tryParse(statistics['viewCount']?.toString() ?? '0') : null,
      likeCount: statistics != null ? int.tryParse(statistics['likeCount']?.toString() ?? '0') : null,
      commentCount: statistics != null ? int.tryParse(statistics['commentCount']?.toString() ?? '0') : null,
      duration: contentDetails?['duration'],
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'channelTitle': channelTitle,
    'channelId': channelId,
    'thumbnailUrl': thumbnailUrl,
    'publishedAt': publishedAt.toIso8601String(),
    'viewCount': viewCount,
    'likeCount': likeCount,
    'commentCount': commentCount,
    'duration': duration,
  };

  @override
  List<Object?> get props => [
    id,
    title,
    description,
    channelTitle,
    channelId,
    thumbnailUrl,
    publishedAt,
    viewCount,
    likeCount,
    commentCount,
    duration,
  ];
}
