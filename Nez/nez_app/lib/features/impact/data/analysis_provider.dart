import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import '../../../shared/services/api_client.dart';
import '../../../shared/services/api_routes.dart';
import '../../feed/data/feed_provider.dart';

/// Result from the backend analyze endpoint.
class AnalysisResult {
  AnalysisResult({
    required this.article,
    required this.wasGenerated,
  });

  /// The article with analysis, context, and impact populated.
  final ApiArticle article;

  /// True if the backend freshly generated the content (vs. serving from DB cache).
  final bool wasGenerated;
}

/// Fetches (or triggers generation of) analysis for a given article.
///
/// Pass the full [ApiArticle] so we can use local data if the backend call fails.
/// The int key is the [article.id].
final analysisProvider = FutureProvider.autoDispose
    .family<AnalysisResult, ApiArticle>((ref, article) async {
  final client = ref.read(apiClientProvider);

  final isMaharashtra = article.language == 'mr' ||
      (article.category ?? '').trim().toLowerCase() == 'maharashtra';

  final queryParams = <String, dynamic>{
    if (isMaharashtra) 'language': 'mr',
    if (isMaharashtra) 'category': 'maharashtra',
    if (article.articleUrl != null && article.articleUrl!.isNotEmpty)
      'url': article.articleUrl,
    if (article.title.isNotEmpty) 'title': article.title,
    'headline_id': article.id,
  };

  Response response;
  try {
    response = await client.client.post(
      ApiRoutes.analyzeArticle(article.id),
      queryParameters: queryParams,
      options: Options(receiveTimeout: const Duration(seconds: 60)),
    );
  } on DioException catch (e) {
    // If we get a 502 Bad Gateway, it's likely the Render 100s timeout on cold start.
    // We retry once because the server is likely awake by now.
    if (e.response?.statusCode == 502) {
      await Future.delayed(const Duration(seconds: 2));
      response = await client.client.post(
        ApiRoutes.analyzeArticle(article.id),
        queryParameters: queryParams,
        options: Options(receiveTimeout: const Duration(seconds: 60)),
      );
    } else {
      rethrow;
    }
  }

  final data = response.data as Map<String, dynamic>;
  final bool wasGenerated = data['generated'] as bool? ?? false;

  // Merge the fresh backend data into the local article.
  final enriched = ApiArticle(
    id: article.id,
    title: article.title,
    articleUrl: article.articleUrl,
    imageUrl: article.imageUrl,
    source: article.source,
    publishedAt: article.publishedAt,
    category: article.category,
    language: article.language ?? (isMaharashtra ? 'mr' : null),
    // Use fresh data from backend, fall back to what we already had.
    overview: (data['overview'] as String?)?.isNotEmpty == true
        ? data['overview'] as String
        : article.overview,
    analysis: (data['analysis'] as String?)?.isNotEmpty == true
        ? data['analysis'] as String
        : article.analysis,
    context: (data['context'] as String?)?.isNotEmpty == true
        ? data['context'] as String
        : article.context,
    impact: (data['impact'] as String?)?.isNotEmpty == true
        ? data['impact'] as String
        : article.impact,
    whyThisMatters: article.whyThisMatters,
  );

  return AnalysisResult(article: enriched, wasGenerated: wasGenerated);
});
