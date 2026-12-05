import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import '../../../core/theme/nez_colors.dart';
import '../../../core/theme/nez_typography.dart';
import '../domain/youtube_video.dart';
import '../../../core/providers/hidden_videos_provider.dart';

/// Widget for playing a YouTube video
class YouTubeVideoPlayer extends StatefulWidget {
  const YouTubeVideoPlayer({
    super.key,
    required this.videoId,
    this.autoPlay = false,
  });

  final String videoId;
  final bool autoPlay;

  @override
  State<YouTubeVideoPlayer> createState() => _YouTubeVideoPlayerState();
}

class _YouTubeVideoPlayerState extends State<YouTubeVideoPlayer> {
  late YoutubePlayerController _controller;

  @override
  void initState() {
    super.initState();
    _controller = YoutubePlayerController(
      initialVideoId: widget.videoId,
      flags: YoutubePlayerFlags(
        autoPlay: widget.autoPlay,
        mute: false,
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return YoutubePlayer(
      controller: _controller,
      showVideoProgressIndicator: true,
      progressIndicatorColor: context.colors.coral,
      progressColors: ProgressBarColors(
        playedColor: context.colors.coral,
        handleColor: context.colors.ink,
      ),
    );
  }
}

/// Widget for displaying a list of YouTube videos
class YouTubeVideoList extends ConsumerWidget {
  const YouTubeVideoList({
    super.key,
    required this.videos,
    this.onVideoTap,
  });

  final List<YouTubeVideo> videos;
  final void Function(YouTubeVideo)? onVideoTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListView.separated(
      padding: EdgeInsets.all(16),
      itemCount: videos.length,
      separatorBuilder: (_, _) => SizedBox(height: 12),
      itemBuilder: (context, index) {
        final video = videos[index];
        return YouTubeVideoCard(
          video: video,
          onTap: () => onVideoTap?.call(video),
        );
      },
    );
  }
}

/// Card widget for displaying a single YouTube video
class YouTubeVideoCard extends ConsumerWidget {
  const YouTubeVideoCard({
    super.key,
    required this.video,
    this.onTap,
  });

  final YouTubeVideo video;
  final VoidCallback? onTap;

  String _formatViewCount(int? count) {
    if (count == null) return '';
    if (count >= 1000000) {
      return '${(count / 1000000).toStringAsFixed(1)}M views';
    } else if (count >= 1000) {
      return '${(count / 1000).toStringAsFixed(1)}K views';
    }
    return '$count views';
  }

  String _formatDuration(DateTime publishedAt) {
    final difference = DateTime.now().difference(publishedAt);
    if (difference.inDays > 365) {
      final years = (difference.inDays / 365).floor();
      return '$years ${years == 1 ? 'year' : 'years'} ago';
    } else if (difference.inDays > 30) {
      final months = (difference.inDays / 30).floor();
      return '$months ${months == 1 ? 'month' : 'months'} ago';
    } else if (difference.inDays > 0) {
      return '${difference.inDays} ${difference.inDays == 1 ? 'day' : 'days'} ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} ${difference.inHours == 1 ? 'hour' : 'hours'} ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} ${difference.inMinutes == 1 ? 'minute' : 'minutes'} ago';
    }
    return 'Just now';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: context.colors.card,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: context.colors.strokeLight, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: context.colors.ink.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Thumbnail
            ClipRRect(
              borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.network(
                      video.thumbnailUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Container(
                        color: context.colors.canvas,
                        child: Icon(Icons.play_circle_outline, size: 48, color: context.colors.muted),
                      ),
                    ),
                    Positioned(
                      bottom: 8,
                      right: 8,
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black87,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Icon(
                          Icons.play_arrow,
                          color: Colors.white,
                          size: 16,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Video info
            Padding(
              padding: EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          video.title,
                          style: NezTextStyle.displayLarge(
                            fontSize: 16,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      SizedBox(width: 8),
                      Theme(
                        data: Theme.of(context).copyWith(
                          splashColor: Colors.transparent,
                          highlightColor: Colors.transparent,
                        ),
                        child: PopupMenuButton<String>(
                          padding: EdgeInsets.zero,
                          icon: Icon(
                            Icons.more_vert_rounded,
                            color: context.colors.muted,
                            size: 20,
                          ),
                          color: context.colors.card,
                          elevation: 4,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(color: context.colors.strokeLight),
                          ),
                          onSelected: (val) {
                            if (val == 'hide') {
                              ref.read(hiddenVideosProvider.notifier).hide(video.id);
                            }
                          },
                          itemBuilder: (context) => [
                            PopupMenuItem(
                              value: 'hide',
                              height: 40,
                              child: Row(
                                children: [
                                  Icon(Icons.report_rounded,
                                      size: 18, color: context.colors.muted),
                                  SizedBox(width: 10),
                                  Text(
                                    'Report this news',
                                    style: NezTextStyle.body(fontSize: 14),
                                  ),
                                ],
                              ),
                            ),
                            PopupMenuItem(
                              value: 'hide',
                              height: 40,
                              child: Row(
                                children: [
                                  Icon(Icons.visibility_off_rounded,
                                      size: 18, color: context.colors.muted),
                                  SizedBox(width: 10),
                                  Text(
                                    'Not interested in it',
                                    style: NezTextStyle.body(fontSize: 14),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          video.channelTitle,
                          style: NezTextStyle.bodySmall(
                            color: context.colors.muted,
                            fontSize: 12,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 4),
                  Row(
                    children: [
                      if (video.viewCount != null) ...[
                        Text(
                          _formatViewCount(video.viewCount),
                          style: NezTextStyle.bodySmall(
                            color: context.colors.muted,
                            fontSize: 12,
                          ),
                        ),
                        SizedBox(width: 8),
                        Text(
                          '•',
                          style: NezTextStyle.bodySmall(
                            color: context.colors.muted,
                            fontSize: 12,
                          ),
                        ),
                        SizedBox(width: 8),
                      ],
                      Text(
                        _formatDuration(video.publishedAt),
                        style: NezTextStyle.bodySmall(
                          color: context.colors.muted,
                          fontSize: 12,
                        ),
                      ),
                    ],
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

/// Search bar for YouTube videos
class YouTubeSearchBar extends StatefulWidget {
  const YouTubeSearchBar({
    super.key,
    this.onSearch,
  });

  final void Function(String)? onSearch;

  @override
  State<YouTubeSearchBar> createState() => _YouTubeSearchBarState();
}

class _YouTubeSearchBarState extends State<YouTubeSearchBar> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onSearch() {
    if (_controller.text.trim().isNotEmpty) {
      widget.onSearch?.call(_controller.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: context.colors.card,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: context.colors.strokeLight, width: 1.5),
      ),
      child: Row(
        children: [
          Icon(Icons.search, color: context.colors.muted, size: 20),
          SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: _controller,
              style: NezTextStyle.body(fontSize: 15),
              decoration: InputDecoration(
                hintText: 'Search YouTube videos...',
                hintStyle: NezTextStyle.body(
                  color: context.colors.muted,
                  fontSize: 15,
                ),
                border: InputBorder.none,
              ),
              onSubmitted: (_) => _onSearch(),
            ),
          ),
          IconButton(
            icon: Icon(Icons.send_rounded, color: context.colors.ink, size: 20),
            onPressed: _onSearch,
          ),
        ],
      ),
    );
  }
}
