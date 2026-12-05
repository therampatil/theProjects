import 'package:flutter/material.dart';
import '../../../../../core/theme/nez_colors.dart';
import '../../../../../core/theme/nez_typography.dart';
import '../../../data/daily_widget_models.dart';
import '../widget_detail_modal.dart';

class MovieOttWidget extends StatelessWidget {
  final DashboardWidget widgetData;
  final Map<String, dynamic>? widgetsContent;
  final VoidCallback? onDelete;

  const MovieOttWidget({
    super.key,
    required this.widgetData,
    this.widgetsContent,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    if (widgetData.type.name == 'movieRecommendations') {
      final recData = widgetsContent?['movie_recs'] as Map<String, dynamic>?;
      final rawRecs = recData?['recommendations'] as List<dynamic>?;
      final recs = (rawRecs != null && rawRecs.isNotEmpty)
          ? rawRecs.take(3).toList()
          : [
              {
                "title": "Dune: Part Two", "reason": "🔥 Trending #1 Sci-Fi Epic", "platform": "JioCinema / Prime",
                "genre": "Sci-Fi / Adventure", "rating": "8.5", "poster_url": "https://image.tmdb.org/t/p/w500/1pdfLPoWu8ZFiBChwvftL7wxIOX.jpg",
                "source": "JustWatch", "url": "https://www.justwatch.com/in/movie/dune-part-two"
              },
              {
                "title": "Panchayat Season 3", "reason": "✨ Top Rated Indian Comedy Drama", "platform": "Amazon Prime Video",
                "genre": "Comedy / Drama", "rating": "8.9", "poster_url": "https://image.tmdb.org/t/p/w500/q3U4nS63K4bH3v1hV4k5X.jpg",
                "source": "JustWatch", "url": "https://www.justwatch.com/in/tv-show/panchayat"
              },
            ];

      return Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: context.colors.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: context.colors.strokeLight, width: 1.2),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Icon(Icons.movie_filter_rounded, size: 18, color: context.colors.coral),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'MOVIE RECOMMENDATIONS',
                          style: NezTextStyle.eyebrow(color: context.colors.ink, fontSize: 10).copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: context.colors.coral.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          'CURATED',
                          style: NezTextStyle.bodySmall(
                            color: context.colors.coral,
                            fontSize: 8.5,
                          ).copyWith(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),
                if (onDelete != null)
                  GestureDetector(
                    onTap: onDelete,
                    child: Icon(Icons.close_rounded, size: 16, color: context.colors.muted),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            if (recs.isEmpty)
              Text(
                'Loading recommendations...',
                style: TextStyle(color: context.colors.muted, fontSize: 13),
              )
            else
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: recs.asMap().entries.map((entry) {
                  final index = entry.key;
                  final rec = entry.value as Map<String, dynamic>;
                  return Padding(
                    padding: EdgeInsets.only(bottom: index == recs.length - 1 ? 0 : 10.0),
                    child: _buildRecItem(context, rec),
                  );
                }).toList(),
              ),
          ],
        ),
      );
    }

    // Default Movies OTT Releases
    final moviesData = widgetsContent?['movies_ott'] as Map<String, dynamic>?;
    final rawMovies = moviesData?['movies'] as List<dynamic>?;
    final moviesList = (rawMovies != null && rawMovies.isNotEmpty)
        ? rawMovies.take(3).toList()
        : [
            {
              "title": "Dune: Part Two", "platform": "JioCinema / Prime Video", "genre": "Sci-Fi / Adventure",
              "release_date": "Recently Released", "release_type": "New OTT Release", "language": "English / Hindi",
              "synopsis": "Paul Atreides unites with Chani and the Fremen to seek revenge against conspirators.",
              "imdb_rating": "8.5/10", "source": "JustWatch", "url": "https://www.justwatch.com/in/movie/dune-part-two"
            },
            {
              "title": "Panchayat Season 3", "platform": "Amazon Prime Video", "genre": "Comedy / Drama",
              "release_date": "Recently Released", "release_type": "Top Rated Series", "language": "Hindi",
              "synopsis": "A comedy-drama revolving around the engineering graduate who takes up a job as a secretary in a remote village.",
              "imdb_rating": "8.9/10", "source": "JustWatch", "url": "https://www.justwatch.com/in/tv-show/panchayat"
            },
          ];

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.colors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: context.colors.strokeLight, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Icon(Icons.movie_outlined, size: 18, color: context.colors.coral),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'MOVIES & OTT RELEASES',
                        style: NezTextStyle.eyebrow(color: context.colors.ink, fontSize: 10).copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                  ],
                ),
              ),
              if (onDelete != null)
                GestureDetector(
                  onTap: onDelete,
                  child: Icon(Icons.close_rounded, size: 16, color: context.colors.muted),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (moviesList.isEmpty)
            Text('Loading movies...', style: TextStyle(color: context.colors.muted, fontSize: 13))
          else
            Row(
              children: moviesList.map((m) {
                final movie = m as Map<String, dynamic>;
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: m == moviesList.last ? 0 : 8.0),
                    child: _MovieCard(movie: movie),
                  ),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }

  Widget _buildRecItem(BuildContext context, Map<String, dynamic> rec) {
    final title = rec['title'] as String? ?? 'Untitled';
    final platform = rec['platform'] as String? ?? 'OTT Streaming';
    final genre = rec['genre'] as String? ?? 'Entertainment';
    final rating = rec['rating']?.toString();
    final posterUrl = rec['poster_url'] as String?;
    final reason = rec['reason'] as String? ?? '';
    final source = rec['source'] as String? ?? 'JustWatch';
    final url = rec['url'] as String? ?? 'https://www.justwatch.com/in';

    return InkWell(
      onTap: () {
        WidgetDetailModal.show(
          context: context,
          title: title,
          category: 'Movie Pick',
          icon: Icons.movie_filter_rounded,
          iconColor: context.colors.coral,
          subtitle: '$platform • $genre',
          body: '${reason.isNotEmpty ? reason : title}\n\nHandpicked recommendation streaming on $platform.',
          keyValues: {
            "Platform": platform,
            if (rating != null && rating.isNotEmpty) "IMDb Rating": "$rating ⭐",
            "Genre": genre,
            if (reason.isNotEmpty) "Highlight": reason,
            "Curator": source,
          },
          actionUrl: url,
          actionLabel: 'Open $source',
        );
      },
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: context.colors.canvas,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Poster thumbnail or stylish placeholder
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: SizedBox(
                width: 46,
                height: 64,
                child: (posterUrl != null && posterUrl.startsWith('http'))
                    ? Image.network(
                        posterUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (ctx, err, stack) => _fallbackPoster(context),
                      )
                    : _fallbackPoster(context),
              ),
            ),
            const SizedBox(width: 12),
            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: NezTextStyle.displayLarge(fontSize: 13.5, color: context.colors.ink),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (rating != null && rating.isNotEmpty) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                          decoration: BoxDecoration(
                            color: Colors.amber.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.star_rounded, size: 12, color: Colors.amber),
                              const SizedBox(width: 2),
                              Text(
                                rating,
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.amber,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                          decoration: BoxDecoration(
                            color: context.colors.ink.withValues(alpha: 0.06),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            platform,
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w600,
                              color: context.colors.ink,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          genre,
                          style: NezTextStyle.bodySmall(fontSize: 10.5, color: context.colors.muted),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  if (reason.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      reason,
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w500,
                        color: context.colors.coral,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _fallbackPoster(BuildContext context) {
    return Container(
      color: context.colors.card,
      child: Center(
        child: Icon(
          Icons.movie_creation_outlined,
          size: 22,
          color: context.colors.coral.withValues(alpha: 0.6),
        ),
      ),
    );
  }
}

class _MovieCard extends StatelessWidget {
  final Map<String, dynamic> movie;

  const _MovieCard({required this.movie});

  @override
  Widget build(BuildContext context) {
    final title = movie['title'] ?? '--';
    final platform = movie['platform'] ?? 'OTT';
    final genre = movie['genre'] ?? '--';
    final releaseDate = movie['release_date'] ?? 'Recently Released';
    final releaseType = movie['release_type'] ?? 'New Release';
    final language = movie['language'] ?? 'Hindi / English';
    final synopsis = movie['synopsis'] ?? '$title is trending on $platform.';
    final imdbRating = movie['imdb_rating'] ?? 'N/A';
    final source = movie['source'] ?? 'JustWatch';
    final url = movie['url'] ?? 'https://www.justwatch.com/in/new';

    return InkWell(
      onTap: () {
        WidgetDetailModal.show(
          context: context,
          title: title,
          category: releaseType,
          icon: Icons.movie_outlined,
          iconColor: context.colors.coral,
          subtitle: 'Source: $source • $platform',
          body: synopsis,
          keyValues: {
            "Platform": platform,
            "Genre": genre,
            "Release Date": releaseDate,
            "Language": language,
            "IMDb Rating": imdbRating,
          },
          actionUrl: url,
          actionLabel: 'Open on $source',
        );
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: context.colors.canvas,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: NezTextStyle.displayLarge(fontSize: 13.5), maxLines: 1, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 2),
            Text(platform, style: NezTextStyle.bodySmall(fontSize: 10.5, color: context.colors.muted), maxLines: 1, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
              decoration: BoxDecoration(
                color: context.colors.coral.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(genre, style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold, color: context.colors.coral), maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
          ],
        ),
      ),
    );
  }
}
