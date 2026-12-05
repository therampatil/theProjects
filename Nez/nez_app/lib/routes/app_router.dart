import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../features/auth/data/auth_provider.dart';
import '../features/auth/data/auth_state.dart';
import '../core/theme/theme_provider.dart';

import '../features/auth/presentation/login_screen.dart';
import '../features/auth/presentation/signup_screen.dart';
import '../features/auth/presentation/verify_email_screen.dart';
import '../features/onboarding/presentation/preferences_screen.dart';
import '../features/onboarding/presentation/preferences2_screen.dart';
import '../features/main_shell.dart';
import '../features/impact/presentation/impact_screen.dart';
import '../features/feed/data/feed_provider.dart';
import '../features/followed_news/presentation/followed_news_screen.dart';
import '../features/help/presentation/privacy_policy_screen.dart';
import '../features/help/presentation/terms_of_service_screen.dart';
import '../core/theme/nez_colors.dart';
import '../core/theme/nez_typography.dart';
import '../shared/widgets/nez_bouncy_button.dart';
import '../features/feed/data/article_model.dart';
import '../shared/services/api_client.dart';

const _publicPaths = {'/login', '/signup', '/verify-email', '/privacy-policy', '/terms-of-service'};

class _AuthRefreshNotifier extends ChangeNotifier {
  _AuthRefreshNotifier(Ref ref) {
    ref.listen<AuthState>(authProvider, (_, _) => notifyListeners());
    ref.listen<bool>(needsPreferencesProvider, (_, _) => notifyListeners());
  }
}

final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

final appRouterProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _AuthRefreshNotifier(ref);
  final initialAuth = ref.read(authProvider);
  final initialLoc = initialAuth.isAuthenticated ? '/home' : '/login';

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: initialLoc,
    refreshListenable: refreshNotifier,
    // Handle incoming deep links: nez://article/<id>
    onException: (context, state, router) {
      final uriStr = state.uri.toString();
      final articleMatch = RegExp(r'article/(\d+)').firstMatch(uriStr);
      if (articleMatch != null) {
        final id = articleMatch.group(1);
        router.go('/article/$id');
        return;
      }
      router.go('/home');
    },
    redirect: (BuildContext context, GoRouterState state) {
      final uri = state.uri;
      final uriStr = uri.toString();

      // Deep link handling for custom scheme nez:// (e.g. nez://article/6295 or nez://home)
      if (uri.scheme == 'nez' || uriStr.startsWith('nez:')) {
        final articleMatch = RegExp(r'article/(\d+)').firstMatch(uriStr);
        if (articleMatch != null) {
          final id = articleMatch.group(1);
          return '/article/$id';
        }
        return '/home';
      }

      final auth = ref.read(authProvider);
      final needsPrefs = ref.read(needsPreferencesProvider);

      if (auth.isLoading) return null;

      final isPublic = _publicPaths.contains(state.matchedLocation);
      final isPrefsPage = state.matchedLocation == '/preferences';
      final isPrefs2Page = state.matchedLocation == '/preferences2';
      final isVerifyPage = state.matchedLocation == '/verify-email';

      // If awaiting email verification, keep user on verify screen.
      if (auth.needsEmailVerification && !isVerifyPage) return '/verify-email';

      if (!auth.isAuthenticated && !isPublic) return '/login';

      if (auth.isAuthenticated) {
        if (isPublic || state.matchedLocation == '/') {
          // Fresh signup flow sets needsPrefs = true → go to preferences once.
          // Normal login never sets needsPrefs → go straight to /home.
          return needsPrefs ? '/preferences' : '/home';
        }
      }

      // Allow navigating to /preferences from settings; don't block it.
      if (auth.isAuthenticated && (isPrefsPage || isPrefs2Page)) return null;

      return null;
    },
    routes: [
      GoRoute(
        path: '/', 
        builder: (context, _) => Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          body: Center(
            child: Image.asset(
              'assets/images/nez_logo.png',
              width: 96,
              height: 96,
              errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
            ),
          ),
        ),
      ),
      GoRoute(path: '/login', builder: (_, _) => Theme(data: nezLightTheme, child: const LoginScreen())),
      GoRoute(path: '/signup', builder: (_, _) => Theme(data: nezLightTheme, child: const SignupScreen())),
      GoRoute(path: '/privacy-policy', builder: (_, _) => const PrivacyPolicyScreen()),
      GoRoute(path: '/terms-of-service', builder: (_, _) => const TermsOfServiceScreen()),
      GoRoute(
        path: '/verify-email',
        builder: (_, _) => Theme(data: nezLightTheme, child: const VerifyEmailScreen()),
      ),
      GoRoute(
        path: '/preferences',
        builder: (_, _) => Theme(data: nezLightTheme, child: const PreferencesScreen()),
      ),
      GoRoute(
        path: '/preferences2',
        builder: (_, _) => Theme(data: nezLightTheme, child: const Preferences2Screen()),
      ),
      GoRoute(
        path: '/article/:id',
        pageBuilder: (context, state) {
          final id = state.pathParameters['id'] ?? '0';
          return MaterialPage(
            key: ValueKey('article_route_$id'),
            child: ArticleDeepLinkPage(
              key: ValueKey('article_page_$id'),
              articleId: id,
            ),
          );
        },
      ),
      GoRoute(path: '/home', builder: (_, _) => MainShell()),
      GoRoute(path: '/following', builder: (_, _) => FollowedNewsScreen()),
    ],
  );
});

/// Resolves an article id into an [ApiArticle] from cache, backend API,
/// or headlines, and displays the ImpactScreen.
class ArticleDeepLinkPage extends ConsumerStatefulWidget {
  const ArticleDeepLinkPage({required this.articleId, super.key});
  final String articleId;

  @override
  ConsumerState<ArticleDeepLinkPage> createState() => _ArticleDeepLinkPageState();
}

class _ArticleDeepLinkPageState extends ConsumerState<ArticleDeepLinkPage> {
  ApiArticle? _article;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _resolveArticle();
    });
  }

  @override
  void didUpdateWidget(covariant ArticleDeepLinkPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.articleId != widget.articleId) {
      setState(() {
        _isLoading = true;
        _article = null;
      });
      _resolveArticle();
    }
  }

  Future<void> _resolveArticle() async {
    final parsedId = int.tryParse(widget.articleId) ?? 0;

    // 1. Check in feedProvider cache
    final feedArticles = ref.read(feedProvider).valueOrNull ?? [];
    final feedIdx = feedArticles.indexWhere((a) => a.id == parsedId);
    if (feedIdx != -1) {
      if (mounted) setState(() { _article = feedArticles[feedIdx]; _isLoading = false; });
      return;
    }

    // 2. Check in headlinesProvider cache
    final headlineArticles = ref.read(headlinesProvider).valueOrNull ?? [];
    final headlineIdx = headlineArticles.indexWhere((a) => a.id == parsedId);
    if (headlineIdx != -1) {
      if (mounted) setState(() { _article = headlineArticles[headlineIdx]; _isLoading = false; });
      return;
    }

    // 2b. Check in maharashtraHeadlinesProvider cache
    final mhArticles = ref.read(maharashtraHeadlinesProvider).valueOrNull ?? [];
    final mhIdx = mhArticles.indexWhere((a) => a.id == parsedId);
    if (mhIdx != -1) {
      if (mounted) setState(() { _article = mhArticles[mhIdx]; _isLoading = false; });
      return;
    }

    // 3. Fetch directly from backend /articles/$parsedId
    if (parsedId > 0) {
      try {
        final client = ref.read(apiClientProvider).client;
        final res = await client.get('/articles/$parsedId');
        if (res.data != null && res.data is Map<String, dynamic>) {
          final art = ApiArticle.fromJson(res.data as Map<String, dynamic>);
          if (mounted) {
            setState(() { _article = art; _isLoading = false; });
            return;
          }
        }
      } catch (_) {}

      // Try /headlines/$parsedId
      try {
        final client = ref.read(apiClientProvider).client;
        final hRes = await client.get('/headlines/$parsedId');
        if (hRes.data != null && hRes.data is Map<String, dynamic>) {
          final art = ApiArticle.fromHeadlineJson(hRes.data as Map<String, dynamic>);
          if (mounted) {
            setState(() { _article = art; _isLoading = false; });
            return;
          }
        }
      } catch (_) {}
    }

    // 4. Check mock allArticles if parsedId corresponds to mock index
    if (parsedId >= 0 && parsedId < allArticles.length) {
      final mock = allArticles[parsedId];
      final art = ApiArticle.fromArticle(mock, id: parsedId);
      if (mounted) {
        setState(() { _article = art; _isLoading = false; });
        return;
      }
    }

    // 5. If feed has any articles, fallback to first article rather than failing completely
    if (headlineArticles.isNotEmpty) {
      if (mounted) setState(() { _article = headlineArticles.first; _isLoading = false; });
      return;
    }
    if (feedArticles.isNotEmpty) {
      if (mounted) setState(() { _article = feedArticles.first; _isLoading = false; });
      return;
    }

    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_article != null) {
      return ImpactScreen(
        article: _article!,
        articleIndex: 0,
      );
    }

    if (_isLoading) {
      return Scaffold(
        backgroundColor: context.colors.canvas,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(
                color: context.colors.coral,
                strokeWidth: 2.5,
              ),
              const SizedBox(height: 16),
              Text(
                'Opening news story...',
                style: NezTextStyle.body(fontSize: 14, color: context.colors.muted),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: context.colors.canvas,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.article_outlined, size: 48, color: context.colors.muted),
                const SizedBox(height: 16),
                Text(
                  'Article Not Available',
                  style: NezTextStyle.displayLarge(fontSize: 20, color: context.colors.ink),
                ),
                const SizedBox(height: 8),
                Text(
                  'This article may have been updated or is no longer available in the feed.',
                  textAlign: TextAlign.center,
                  style: NezTextStyle.body(fontSize: 13, color: context.colors.muted),
                ),
                const SizedBox(height: 24),
                NezBouncyButton(
                  onTap: () => context.go('/home'),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    decoration: BoxDecoration(
                      color: context.colors.coral,
                      borderRadius: BorderRadius.circular(40),
                      border: Border.all(color: context.colors.strokeInk, width: 1.5),
                    ),
                    child: Text(
                      'Browse Latest News',
                      style: NezTextStyle.displayLarge(fontSize: 13, color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
