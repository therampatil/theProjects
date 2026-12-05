import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/services/api_client.dart';
import '../../../shared/services/api_routes.dart';
import '../../../core/services/home_widget_service.dart';
import 'article_model.dart';

// ──────────────────────────────────────────────
// API ARTICLE MODEL (from backend)
// ──────────────────────────────────────────────
class ApiArticle {
  ApiArticle({
    required this.id,
    required this.title,
    this.articleUrl,
    this.imageUrl,
    this.source,
    this.publishedAt,
    this.category,
    this.language,
    this.overview,
    this.whyThisMatters,
    this.context,
    this.impact,
    this.analysis,
  });

  final int id;
  final String title;
  final String? articleUrl;
  final String? imageUrl;
  final String? source;
  final DateTime? publishedAt;

  /// Category tag — matches values in _feedCategories on HomeScreen
  /// (e.g. 'Technology', 'Laws', 'Business', 'Maharashtra', etc.)
  final String? category;

  /// Language code (e.g. 'mr' for Marathi, 'en' for English)
  final String? language;

  // ── News article breakdown fields ──────────────────────────
  /// What Happened — plain prose paragraph.
  final String? overview;

  /// Why This Matters — plain prose paragraph.
  final String? whyThisMatters;

  /// Context / What You Should Know — plain prose paragraph.
  final String? context;

  /// Impact / Why It Matters — plain prose paragraph (often parsed into bullets).
  final String? impact;

  /// Analysis — plain prose paragraph.
  final String? analysis;

  /// Parsed bullet list from [whyThisMatters].
  List<String> get whyItMattersBullets {
    if (whyThisMatters == null || whyThisMatters!.trim().isEmpty) return [];
    return whyThisMatters!
        .split('\n')
        .map((b) => b.replaceFirst(RegExp(r'^[•\-\*]\s*'), '').trim())
        .where((b) => b.isNotEmpty)
        .toList();
  }

  factory ApiArticle.fromJson(Map<String, dynamic> json) {
    return ApiArticle(
      id: json['id'] as int,
      title: (json['title'] ?? json['headline']) as String,
      articleUrl: (json['url'] ?? json['article_url']) as String?,
      imageUrl:
          (json['image_url'] ??
                  json['imageUrl'] ??
                  json['image'] ??
                  json['url_to_image'])
              as String?,
      source: json['source'] as String?,
      publishedAt: json['published_at'] != null
          ? DateTime.tryParse(json['published_at'] as String)
          : (json['created_at'] != null
              ? DateTime.tryParse(json['created_at'] as String)
              : null),
      category: json['category'] as String?,
      language: json['language'] as String? ??
          (json['category']?.toString().trim().toLowerCase() == 'maharashtra'
              ? 'mr'
              : null),
      overview: json['overview'] as String?,
      whyThisMatters: (json['impact'] ?? json['why_this_matters']) as String?,
      context: (json['context'] ?? json['impact']) as String?,
      impact: (json['impact'] ?? json['why_this_matters']) as String?,
      analysis: json['analysis'] as String?,
    );
  }

  factory ApiArticle.fromHeadlineJson(Map<String, dynamic> json) {
    final cat = json['category'] as String?;
    final isMh = (cat ?? '').trim().toLowerCase() == 'maharashtra';
    return ApiArticle(
      id: json['id'] as int,
      title: (json['headline'] ?? json['title'] ?? '') as String,
      articleUrl: (json['article_url'] ?? json['url']) as String?,
      imageUrl:
          (json['image_url'] ??
                  json['imageUrl'] ??
                  json['image'] ??
                  json['url_to_image'])
              as String?,
      source: json['source'] as String?,
      publishedAt: json['published_at'] != null
          ? DateTime.tryParse(json['published_at'] as String)
          : (json['created_at'] != null
              ? DateTime.tryParse(json['created_at'] as String)
              : null),
      category: cat,
      language: json['language'] as String? ?? (isMh ? 'mr' : null),
      overview: json['overview'] as String?,
      whyThisMatters: (json['impact'] ?? json['why_this_matters']) as String?,
      context: (json['context'] ?? json['impact']) as String?,
      impact: (json['impact'] ?? json['why_this_matters']) as String?,
      analysis: json['analysis'] as String?,
    );
  }

  /// Convert a static [Article] (mock data) into an [ApiArticle] so
  /// screens that still use the local article list can open ImpactScreen.
  factory ApiArticle.fromArticle(Article local, {int id = 0}) {
    final imp = local.impact;
    return ApiArticle(
      id: id,
      title: local.headline,
      source: local.source,
      category: local.category,
      overview: imp?.whatHappened,
      analysis: imp?.analysis,
      whyThisMatters: imp?.whyItMatters.map((b) => '• $b').join('\n'),
      context: imp?.whatYouShouldKnow,
      impact: imp?.whyItMatters.map((b) => '• $b').join('\n'),
    );
  }

  /// Human-readable relative time string.
  String get timeAgo {
    if (publishedAt == null) return '';
    final diff = DateTime.now().difference(publishedAt!.toLocal());
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ApiArticle && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}

// ──────────────────────────────────────────────
// UNIFIED HOME SCREEN DATA
// ──────────────────────────────────────────────

/// Data class holding everything the home screen needs in one payload.
class HomeScreenData {
  HomeScreenData({
    required this.headlines,
    this.divide,
    this.unreadCount = 0,
  });

  final List<ApiArticle> headlines;
  final DailyDivideData? divide;
  final int unreadCount;
}

/// Single provider that fetches the unified /feed/home endpoint.
/// This eliminates 3+ separate API round-trips on the home screen.
final homeScreenProvider = FutureProvider.autoDispose<HomeScreenData>((ref) async {
  ref.keepAlive();
  final client = ref.read(apiClientProvider).client;

  try {
    final response = await client.get(ApiRoutes.feedHome);
    final data = response.data as Map<String, dynamic>;

    // Parse headlines
    final headlinesList = data['headlines'] as List<dynamic>? ?? [];
    final headlines = headlinesList
        .map((e) => ApiArticle.fromHeadlineJson(e as Map<String, dynamic>))
        .toList();

    if (headlines.isNotEmpty) {
      NezHomeWidgetService.updateWithTopHeadlines(headlines);
    }

    // Parse divide
    DailyDivideData? divide;
    if (data['divide'] != null) {
      divide = DailyDivideData.fromJson(data['divide'] as Map<String, dynamic>);
    }

    // Parse unread count
    final unreadCount = data['unread_count'] as int? ?? 0;

    return HomeScreenData(
      headlines: headlines,
      divide: divide,
      unreadCount: unreadCount,
    );
  } catch (_) {
    // Fallback: try the old individual endpoints if unified isn't deployed yet
    return _fallbackHomeScreenFetch(client);
  }
});

/// Fallback for backward compatibility if the /feed/home endpoint isn't deployed.
Future<HomeScreenData> _fallbackHomeScreenFetch(dynamic client) async {
  List<ApiArticle> headlines = [];
  try {
    final response = await client.get(
      ApiRoutes.headlinesLatest,
      queryParameters: {'limit': 12},
    );
    final list = response.data as List<dynamic>;
    headlines = list
        .map((e) => ApiArticle.fromHeadlineJson(e as Map<String, dynamic>))
        .toList();
    if (headlines.isNotEmpty) {
      NezHomeWidgetService.updateWithTopHeadlines(headlines);
    }
  } catch (_) {}

  return HomeScreenData(headlines: headlines);
}


// ──────────────────────────────────────────────
// DERIVED PROVIDERS (backward-compatible thin wrappers)
// ──────────────────────────────────────────────

/// Headlines derived from the unified home screen provider.
final headlinesProvider = FutureProvider.autoDispose<List<ApiArticle>>((ref) async {
  final home = await ref.watch(homeScreenProvider.future);
  return home.headlines;
});

/// Dedicated provider for Maharashtra Marathi headlines (from maharashtra_headlines table).
final maharashtraHeadlinesProvider = FutureProvider.autoDispose<List<ApiArticle>>((ref) async {
  final client = ref.read(apiClientProvider).client;
  try {
    final response = await client.get(
      ApiRoutes.headlinesMaharashtraLatest,
      queryParameters: {'limit': 12},
    );
    final list = response.data as List<dynamic>;
    final mhList = list
        .map((e) {
          final map = Map<String, dynamic>.from(e as Map);
          map['category'] ??= 'Maharashtra';
          map['language'] ??= 'mr';
          return ApiArticle.fromHeadlineJson(map);
        })
        .toList();
    if (mhList.isNotEmpty) {
      NezHomeWidgetService.updateWithMaharashtraHeadlines(mhList);
    }
    return mhList;
  } catch (_) {
    // Fallback 1: try /feed/home?category=maharashtra
    try {
      final response = await client.get(
        ApiRoutes.feedHome,
        queryParameters: {'category': 'maharashtra'},
      );
      final data = response.data as Map<String, dynamic>;
      final list = (data['headlines'] as List<dynamic>?) ?? [];
      return list
          .map((e) {
            final map = Map<String, dynamic>.from(e as Map);
            map['category'] ??= 'Maharashtra';
            map['language'] ??= 'mr';
            return ApiArticle.fromHeadlineJson(map);
          })
          .toList();
    } catch (_) {
      // Fallback 2: try /articles/maharashtra
      final response = await client.get(
        ApiRoutes.articlesMaharashtra,
        queryParameters: {'limit': 12},
      );
      final list = response.data as List<dynamic>;
      return list
          .map((e) {
            final map = Map<String, dynamic>.from(e as Map);
            map['category'] ??= 'Maharashtra';
            map['language'] ??= 'mr';
            return ApiArticle.fromJson(map);
          })
          .toList();
    }
  }
});

/// Unread count derived from the unified home screen provider.
final homeUnreadCountProvider = Provider<int>((ref) {
  final home = ref.watch(homeScreenProvider);
  return home.valueOrNull?.unreadCount ?? 0;
});

/// Daily Divide derived from the unified home screen provider.
final dailyDivideProvider = FutureProvider.autoDispose<DailyDivideData?>((ref) async {
  final home = await ref.watch(homeScreenProvider.future);
  return home.divide;
});


// ──────────────────────────────────────────────
// FEED PROVIDER (personalized, JWT-authenticated)
// ──────────────────────────────────────────────
final feedProvider = FutureProvider.autoDispose<List<ApiArticle>>((ref) async {
  ref.keepAlive();
  final client = ref.read(apiClientProvider).client;
  final response = await client.get(
    ApiRoutes.feed,
    queryParameters: {'limit': 20},
  );
  final list = response.data['articles'] as List<dynamic>;
  return list
      .map((e) => ApiArticle.fromJson(e as Map<String, dynamic>))
      .toList();
});

// ──────────────────────────────────────────────
// MAHARASHTRA FEED PROVIDER (dedicated table)
// ──────────────────────────────────────────────
final maharashtraFeedProvider = FutureProvider.autoDispose<List<ApiArticle>>((ref) async {
  ref.keepAlive();
  final client = ref.read(apiClientProvider).client;
  try {
    final response = await client.get(
      ApiRoutes.articlesMaharashtra,
      queryParameters: {'limit': 50},
    );
    final list = response.data as List<dynamic>;
    return list
        .map((e) => ApiArticle.fromJson(e as Map<String, dynamic>))
        .toList();
  } catch (e) {
    // Resilient fallback in case dedicated route is waiting on deploy:
    try {
      final response = await client.get(
        '/articles/',
        queryParameters: {'category': 'Maharashtra', 'limit': 50},
      );
      final list = response.data as List<dynamic>;
      return list
          .map((e) => ApiArticle.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      rethrow;
    }
  }
});

// ──────────────────────────────────────────────
// SEARCH PROVIDER (server-side article search)
// ──────────────────────────────────────────────
final searchArticlesProvider = FutureProvider.autoDispose
    .family<List<ApiArticle>, String>((ref, query) async {
      final normalizedQuery = query.trim();
      if (normalizedQuery.isEmpty) {
        return [];
      }

      final client = ref.read(apiClientProvider).client;
      final response = await client.get(
        ApiRoutes.articlesSearch,
        queryParameters: {'q': normalizedQuery, 'limit': 50},
      );
      final list = response.data as List<dynamic>;
      return list
          .map((e) => ApiArticle.fromJson(e as Map<String, dynamic>))
          .toList();
    });

// ──────────────────────────────────────────────
// TRENDING TOPICS PROVIDER
// ──────────────────────────────────────────────
final trendingTopicsProvider = FutureProvider.autoDispose<List<String>>((ref) async {
  try {
    final client = ref.read(apiClientProvider).client;
    final response = await client.get(ApiRoutes.articlesTrendingTopics);
    final list = response.data as List<dynamic>;
    return list.map((e) => e.toString()).toList();
  } catch (_) {
    return [];
  }
});

// ──────────────────────────────────────────────
// THE DIVIDE DATA CLASS
// ──────────────────────────────────────────────
class DailyDivideData {
  DailyDivideData({
    required this.id,
    required this.title,
    required this.description,
    required this.tags,
    required this.argumentFor,
    required this.argumentAgainst,
    required this.voteForCount,
    required this.voteAgainstCount,
    this.userStance,
  });

  final int id;
  final String title;
  final String description;
  final List<String> tags;
  final String argumentFor;
  final String argumentAgainst;
  final int voteForCount;
  final int voteAgainstCount;
  final String? userStance;

  factory DailyDivideData.fromJson(Map<String, dynamic> json) {
    return DailyDivideData(
      id: json['id'] as int,
      title: json['title'] as String,
      description: json['description'] as String? ?? '',
      tags: List<String>.from(json['tags'] ?? []),
      argumentFor: json['argument_for'] as String? ?? '',
      argumentAgainst: json['argument_against'] as String? ?? '',
      voteForCount: json['vote_for_count'] as int? ?? 0,
      voteAgainstCount: json['vote_against_count'] as int? ?? 0,
      userStance: json['user_stance'] as String?,
    );
  }
}
