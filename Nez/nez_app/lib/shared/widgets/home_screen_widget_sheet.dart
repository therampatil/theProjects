import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/services/home_widget_service.dart';
import '../../core/theme/nez_colors.dart';
import '../../core/theme/nez_typography.dart';
import '../../features/feed/data/feed_provider.dart';

void showHomeScreenWidgetSheet(BuildContext context, {ApiArticle? article}) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => HomeScreenWidgetSheet(article: article),
  );
}

class HomeScreenWidgetSheet extends ConsumerStatefulWidget {
  final ApiArticle? article;

  const HomeScreenWidgetSheet({super.key, this.article});

  @override
  ConsumerState<HomeScreenWidgetSheet> createState() =>
      _HomeScreenWidgetSheetState();
}

class _HomeScreenWidgetSheetState extends ConsumerState<HomeScreenWidgetSheet> {
  late PageController _pageController;
  late String _selectedFeedType;
  int _currentIndex = 0;
  bool _isPinning = false;
  bool _hasInitializedIndex = false;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    final cat = (widget.article?.category ?? '').toLowerCase();
    final isMh = cat == 'maharashtra' || widget.article?.language == 'mr';
    _selectedFeedType = isMh ? 'maharashtra' : 'top';
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  String _formatTimeAgo(DateTime? date) {
    if (date == null) return 'Just now';
    final diff = DateTime.now().difference(date);
    if (diff.inDays > 0) return '${diff.inDays}d ago';
    if (diff.inHours > 0) return '${diff.inHours}h ago';
    if (diff.inMinutes > 0) return '${diff.inMinutes}m ago';
    return 'Just now';
  }

  @override
  Widget build(BuildContext context) {
    final rawList = _selectedFeedType == 'maharashtra'
        ? (ref.watch(maharashtraHeadlinesProvider).valueOrNull ?? [])
        : (ref.watch(headlinesProvider).valueOrNull ?? []);

    // Prepare list of articles
    List<ApiArticle> articles = List<ApiArticle>.from(rawList);
    if (articles.isEmpty) {
      if (widget.article != null) {
        articles = [widget.article!];
      } else if (_selectedFeedType == 'maharashtra') {
        articles = [
          ApiArticle(
            id: 6295,
            title: 'महाराष्ट्रात नव्या पायाभूत सुविधा प्रकल्पांना राज्य मंत्रिमंडळाची मंजुरी',
            overview:
                'मुंबई, पुणे आणि नागपूर दरम्यान जलद दळणवळणासाठी नवीन महामार्ग आणि मेट्रो प्रकल्पांना चालना मिळणार.',
            category: 'MAHARASHTRA',
            source: 'महाराष्ट्र वार्ता',
            language: 'mr',
            publishedAt: DateTime.now(),
          ),
          ApiArticle(
            id: 6296,
            title: 'शेतकऱ्यांसाठी नवीन सिंचन योजना आणि सौर ऊर्जा अनुदानाची घोषणा',
            overview:
                'राज्यातील कोरडवाहू भागातील शेतकऱ्यांसाठी सिंचन सुविधा बळकट करण्यासाठी विशेष निधी वाटप.',
            category: 'MAHARASHTRA',
            source: 'महाराष्ट्र वार्ता',
            language: 'mr',
            publishedAt: DateTime.now().subtract(const Duration(hours: 2)),
          ),
        ];
      } else {
        articles = [
          ApiArticle(
            id: 1,
            title: 'India Pushes for Human-Centric AI Governance at Global Summit',
            overview:
                'New policy framework prioritizes data transparency, public safety, and ethical deployments across tech sectors.',
            category: 'TECH & AI',
            source: 'Nez Wire',
            publishedAt: DateTime.now(),
          ),
          ApiArticle(
            id: 2,
            title:
                'Global Chip Consortium Announces ₹76,000 Cr Semiconductor Expansion',
            overview:
                'Major semiconductor ecosystem development planned across multiple Indian tech hubs to bolster supply resilience.',
            category: 'BUSINESS',
            source: 'Nez Wire',
            publishedAt: DateTime.now().subtract(const Duration(hours: 1)),
          ),
        ];
      }
    } else if (widget.article != null &&
        !articles.any((a) => a.id == widget.article!.id)) {
      articles.insert(0, widget.article!);
    }

    final totalCards = articles.length.clamp(1, 12);
    final displayArticles = articles.take(totalCards).toList();

    // Auto-select initial page if an article was provided
    if (!_hasInitializedIndex && widget.article != null) {
      final foundIdx =
          displayArticles.indexWhere((a) => a.id == widget.article!.id);
      if (foundIdx >= 0) {
        _currentIndex = foundIdx;
        _pageController = PageController(initialPage: foundIdx);
        _hasInitializedIndex = true;
      }
    }

    final currentArticle =
        displayArticles[_currentIndex.clamp(0, totalCards - 1)];

    return Container(
      decoration: BoxDecoration(
        color: context.colors.canvas,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
              20, 12, 20, MediaQuery.of(context).viewInsets.bottom + 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Drag handle
              Center(
                child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: context.colors.strokeLight,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'MOBILE HOME SCREEN WIDGET',
                      style: NezTextStyle.eyebrow(
                              color: context.colors.coral, fontSize: 10)
                          .copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Interactive Headlines Widget',
                      style: NezTextStyle.displayLarge(
                          fontSize: 18, color: context.colors.ink),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: Icon(Icons.close_rounded,
                    color: context.colors.ink, size: 22),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Feed Type Switcher (Top Stories vs Maharashtra)
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: context.colors.card,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: context.colors.strokeLight),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _FeedToggleTab(
                    label: 'Top Stories',
                    icon: Icons.public_rounded,
                    isSelected: _selectedFeedType == 'top',
                    onTap: () {
                      if (_selectedFeedType != 'top') {
                        setState(() {
                          _selectedFeedType = 'top';
                          _currentIndex = 0;
                        });
                        _pageController.jumpToPage(0);
                      }
                    },
                  ),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: _FeedToggleTab(
                    label: 'Maharashtra (महाराष्ट्र)',
                    icon: Icons.flag_rounded,
                    isSelected: _selectedFeedType == 'maharashtra',
                    onTap: () {
                      if (_selectedFeedType != 'maharashtra') {
                        setState(() {
                          _selectedFeedType = 'maharashtra';
                          _currentIndex = 0;
                        });
                        _pageController.jumpToPage(0);
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          Text(
            _selectedFeedType == 'maharashtra'
                ? 'Showing Maharashtra headlines. Swipe horizontally or tap ‹ and › on the widget to browse cards!'
                : 'Showing Top national & global headlines. Swipe horizontally or tap ‹ and › on the widget to browse cards!',
            style: NezTextStyle.bodySmall(
                color: context.colors.muted, fontSize: 12),
          ),
          const SizedBox(height: 12),

          // Horizontal Carousel Preview
          SizedBox(
            height: 235,
            child: PageView.builder(
              controller: _pageController,
              itemCount: totalCards,
              onPageChanged: (index) {
                setState(() => _currentIndex = index);
              },
              itemBuilder: (context, index) {
                final a = displayArticles[index];
                final title =
                    a.title.replaceAll(RegExp(r'\s+'), ' ').trim();
                final summary =
                    (a.overview != null && a.overview!.trim().isNotEmpty)
                        ? a.overview!.trim()
                        : ((a.whyThisMatters != null &&
                                a.whyThisMatters!.trim().isNotEmpty)
                            ? a.whyThisMatters!.trim()
                            : 'Tap to read full 360° coverage on Nez.');
                final category = _selectedFeedType == 'maharashtra'
                    ? 'MAHARASHTRA'
                    : (a.category ?? 'TOP STORY').toUpperCase();
                final source = a.source ?? 'Nez Wire';
                final timeAgo = _formatTimeAgo(a.publishedAt);

                return _WidgetPreviewCard(
                  title: title,
                  summary: summary,
                  category: category,
                  source: source,
                  timeAgo: timeAgo,
                  imageUrl: a.imageUrl,
                  feedType: _selectedFeedType,
                  onToggleFeed: () {
                    setState(() {
                      _selectedFeedType = _selectedFeedType == 'maharashtra' ? 'top' : 'maharashtra';
                      _currentIndex = 0;
                    });
                    _pageController.jumpToPage(0);
                  },
                  currentIndex: index,
                  totalCards: totalCards,
                  onPrev: () {
                    if (index > 0) {
                      _pageController.previousPage(
                        duration: const Duration(milliseconds: 260),
                        curve: Curves.easeInOut,
                      );
                    } else {
                      _pageController.animateToPage(
                        totalCards - 1,
                        duration: const Duration(milliseconds: 260),
                        curve: Curves.easeInOut,
                      );
                    }
                  },
                  onNext: () {
                    if (index < totalCards - 1) {
                      _pageController.nextPage(
                        duration: const Duration(milliseconds: 260),
                        curve: Curves.easeInOut,
                      );
                    } else {
                      _pageController.animateToPage(
                        0,
                        duration: const Duration(milliseconds: 260),
                        curve: Curves.easeInOut,
                      );
                    }
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 12),

          // Dots Indicator
          Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(totalCards, (idx) {
                final isSelected = idx == _currentIndex;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: isSelected ? 18 : 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? context.colors.coral
                        : context.colors.strokeLight,
                    borderRadius: BorderRadius.circular(3),
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: 16),

          // Primary Pin Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _isPinning
                  ? null
                  : () async {
                      final nav = Navigator.of(context);
                      setState(() => _isPinning = true);
                      await NezHomeWidgetService.pinHeadlineWidget(
                        context,
                        article: currentArticle,
                        allArticles: displayArticles,
                        feedType: _selectedFeedType,
                      );
                      if (mounted) {
                        setState(() => _isPinning = false);
                        nav.pop();
                      }
                    },
              icon: _isPinning
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white),
                    )
                  : const Icon(Icons.add_to_home_screen_rounded, size: 18),
              label: Text(
                _isPinning
                    ? 'PINNING WIDGET...'
                    : (_selectedFeedType == 'maharashtra'
                        ? 'ADD MAHARASHTRA WIDGET'
                        : 'ADD WIDGET TO HOME SCREEN'),
                style: NezTextStyle.eyebrow(
                        color: Colors.white, fontSize: 11.5)
                    .copyWith(fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: context.colors.coral,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
                elevation: 0,
              ),
            ),
          ),
          const SizedBox(height: 10),

          // Tip
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: context.colors.card,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: context.colors.strokeLight),
            ),
            child: Row(
              children: [
                Icon(Icons.touch_app_rounded,
                    size: 15, color: context.colors.coral),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Tip: On your home screen widget, tap the category badge to toggle between Top Stories and Maharashtra headlines at any time!',
                    style: NezTextStyle.bodySmall(
                        color: context.colors.muted, fontSize: 11),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  ),
);
  }
}

class _FeedToggleTab extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _FeedToggleTab({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? context.colors.coral : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        alignment: Alignment.center,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 14,
              color: isSelected ? Colors.white : context.colors.muted,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                  color: isSelected ? Colors.white : context.colors.ink,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WidgetPreviewCard extends StatelessWidget {
  final String title;
  final String summary;
  final String category;
  final String source;
  final String timeAgo;
  final String? imageUrl;
  final String feedType;
  final VoidCallback onToggleFeed;
  final int currentIndex;
  final int totalCards;
  final VoidCallback onPrev;
  final VoidCallback onNext;

  const _WidgetPreviewCard({
    required this.title,
    required this.summary,
    required this.category,
    required this.source,
    required this.timeAgo,
    this.imageUrl,
    required this.feedType,
    required this.onToggleFeed,
    required this.currentIndex,
    required this.totalCards,
    required this.onPrev,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    final hasImage = imageUrl != null && imageUrl!.trim().isNotEmpty;
    final isMaharashtra = feedType == 'maharashtra';

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFF16161B),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF2E2E3A), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(19),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Header Band
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              color: const Color(0xFF0D0D12),
              child: Row(
                children: [
                  Container(
                    width: 20,
                    height: 20,
                    decoration: const BoxDecoration(
                      color: Color(0xFFFFE043),
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: const Text(
                      'N',
                      style: TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.w900,
                        fontSize: 11,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      category,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 6),
                  // Dedicated Feed Switch Toggle Pill
                  GestureDetector(
                    onTap: onToggleFeed,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 7, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFF271C1B),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                            color: const Color(0xFFFF5238).withValues(alpha: 0.6)),
                      ),
                      child: Text(
                        isMaharashtra ? '🌐 TOP STORIES' : '⚡ MH NEWS',
                        style: const TextStyle(
                          color: Color(0xFFFF6E57),
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  const Spacer(),
                  // Prev Button
                  GestureDetector(
                    onTap: onPrev,
                    child: Container(
                      width: 28,
                      height: 24,
                      decoration: BoxDecoration(
                        color: const Color(0xFF22222C),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFF3A3A4A)),
                      ),
                      alignment: Alignment.center,
                      child: const Text(
                        '‹',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          height: 1,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 5),
                  // Counter Badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 7, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFF5238),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${currentIndex + 1}/$totalCards',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9.5,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  const SizedBox(width: 5),
                  // Next Button
                  GestureDetector(
                    onTap: onNext,
                    child: Container(
                      width: 28,
                      height: 24,
                      decoration: BoxDecoration(
                        color: const Color(0xFF22222C),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFF3A3A4A)),
                      ),
                      alignment: Alignment.center,
                      child: const Text(
                        '›',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          height: 1,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Card Body
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Container(
                            width: 3.5,
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFE043),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              title,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                height: 1.2,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (hasImage) ...[
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(7),
                        child: Image.network(
                          imageUrl!,
                          height: 64,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              const SizedBox.shrink(),
                        ),
                      ),
                    ],
                    const SizedBox(height: 4),
                    Expanded(
                      child: Text(
                        summary,
                        style: const TextStyle(
                          color: Color(0xFFA6A6B2),
                          fontSize: 10.5,
                          height: 1.25,
                        ),
                        maxLines: hasImage ? 1 : 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Container(
                      height: 1,
                      color: const Color(0xFF24242E),
                      margin: const EdgeInsets.symmetric(vertical: 3),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '$source • $timeAgo',
                            style: const TextStyle(
                              color: Color(0xFF8E8E98),
                              fontSize: 9.5,
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Text(
                          'READ ON NEZ ➔',
                          style: TextStyle(
                            color: Color(0xFFFF5238),
                            fontSize: 9.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
