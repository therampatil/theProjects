// ──────────────────────────────────────────────
// NOTIFICATION MODEL
// ──────────────────────────────────────────────
enum NotificationType { breakingNews, daily12, followedTopic, perspectiveUpdate, pollResult, weeklyRecap, streakReminder, savedStoryUpdate, system, general }

class NezNotification {
  NezNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.timeAgo,
    this.isRead = false,
    this.sourceName,
    this.imageUrl,
    this.deepLink,
    this.category = 'general',
  });

  final String id;
  final NotificationType type;
  final String title;
  final String body;
  final String timeAgo;
  final bool isRead;
  final String? sourceName;
  final String? imageUrl;
  final String? deepLink;
  final String category;

  NezNotification copyWith({bool? isRead}) => NezNotification(
    id: id,
    type: type,
    title: title,
    body: body,
    timeAgo: timeAgo,
    isRead: isRead ?? this.isRead,
    sourceName: sourceName,
    imageUrl: imageUrl,
    deepLink: deepLink,
    category: category,
  );
}

// ──────────────────────────────────────────────
// MOCK NOTIFICATION DATA
// ──────────────────────────────────────────────
final List<NezNotification> mockNotifications = [
  NezNotification(
    id: 'n1',
    type: NotificationType.daily12,
    title: 'AI Insight Ready',
    body:
        'Your daily AI briefing on "India\'s Tech Policy" is ready. Tap to explore key takeaways.',
    timeAgo: 'Just now',
    sourceName: 'Nez AI',
    deepLink: '/article/0',
  ),
  NezNotification(
    id: 'n2',
    type: NotificationType.breakingNews,
    title: 'Market Update',
    body:
        'Sensex gains 450 points as RBI holds rates. Check your watchlist for top movers.',
    timeAgo: '15 min ago',
    sourceName: 'Economic Times',
    deepLink: '/article/1',
  ),
  NezNotification(
    id: 'n3',
    type: NotificationType.general,
    title: 'New Analysis Available',
    body:
        'AI has summarised the Supreme Court\'s ruling on digital privacy. Read the 2-min brief.',
    timeAgo: '1 hr ago',
    sourceName: 'Nez AI',
    deepLink: '/article/4',
  ),
  NezNotification(
    id: 'n4',
    type: NotificationType.general,
    title: 'Budget Alert',
    body:
        'Finance Ministry releases mid-year budget review. New tax slabs may affect your savings.',
    timeAgo: '3 hr ago',
    sourceName: 'LiveMint',
    deepLink: '/article/2',
  ),
  NezNotification(
    id: 'n5',
    type: NotificationType.weeklyRecap,
    title: 'Weekly AI Digest',
    body:
        'Your personalised week-in-review is ready — 5 stories, 3 key themes, 1 deep-dive.',
    timeAgo: '6 hr ago',
    sourceName: 'Nez AI',
    isRead: true,
    deepLink: '/home',
  ),
  NezNotification(
    id: 'n6',
    type: NotificationType.breakingNews,
    title: 'Investment Insight',
    body:
        'Gold hits ₹75,000 per 10g. Analysts suggest re-evaluating portfolio allocation.',
    timeAgo: '8 hr ago',
    sourceName: 'Business Standard',
    isRead: true,
    deepLink: '/article/1',
  ),
  NezNotification(
    id: 'n7',
    type: NotificationType.daily12,
    title: 'Climate Story',
    body:
        'New Climate Council agreements decoded — understand the impact on Indian industries.',
    timeAgo: 'Yesterday',
    sourceName: 'Nez AI',
    isRead: true,
    deepLink: '/article/3',
  ),
  NezNotification(
    id: 'n8',
    type: NotificationType.breakingNews,
    title: 'Currency Alert',
    body:
        'Rupee strengthens to ₹83.2 vs USD. Positive signal for import-heavy sectors.',
    timeAgo: 'Yesterday',
    sourceName: 'Reuters',
    isRead: true,
    deepLink: '/article/2',
  ),
];
