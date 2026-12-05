class ApiRoutes {
  ApiRoutes._();

  static const feed = '/feed/';
  static const feedHome = '/feed/home';
  static const feedDivideLatest = '/feed/divide/latest';
  static const feedBigPictureLatest = '/feed/big-picture/latest';

  static const headlinesLatest = '/headlines/latest/';
  static const headlinesLatestNoSlash = '/headlines/latest';
  static const headlinesMaharashtraLatest = '/headlines/maharashtra/latest';
  static const headlinesMaharashtra = '/headlines/maharashtra';
  static const headlinesList = '/headlines/';
  static const headlinesListNoSlash = '/headlines';
  static const articlesSearch = '/articles/search';
  static const articlesTrendingTopics = '/articles/trending-topics';
  static const articlesMaharashtra = '/articles/maharashtra';
  static String analyzeArticle(int articleId) => '/articles/$articleId/analyze';

  static const followedStories = '/followed-stories/';
  static const followedStoriesNoSlash = '/followed-stories';
  static const followedStoriesFeed = '/followed-stories/feed';

  static const userBookmarks = '/users/me/bookmarks';
  static String userBookmarkById(int articleId) =>
      '/users/me/bookmarks/$articleId';

  // ── AI Chat ───────────────────────────────────────────────────────────────
  static String chatForArticle(int articleId) => '/chat/$articleId';
  
  // ── Nez Daily ─────────────────────────────────────────────────────────────
  static const dailyEdition = '/daily/edition';
  static const dailyTopics = '/daily/topics';
  static const dailyRefresh = '/daily/refresh';
  static const dailyDashboard = '/daily/dashboard';
  static const dailyWidgetsAll = '/daily/widgets/all';
  static String dailyTemplate(String templateId) => '/daily/dashboard/template/$templateId';
}
