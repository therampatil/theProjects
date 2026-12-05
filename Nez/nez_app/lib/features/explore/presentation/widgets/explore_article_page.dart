import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/theme/nez_colors.dart';
import '../../../../core/theme/nez_typography.dart';
import '../../../../core/providers/hidden_articles_provider.dart';
import '../../../../shared/widgets/full_screen_image_viewer.dart';
import '../../../../shared/widgets/nez_card.dart';
import '../../../../shared/widgets/nez_story_share_sheet.dart';
import '../../../../shared/widgets/news_ai_chat_sheet.dart';
import '../../../feed/data/feed_provider.dart';
import '../../../impact/presentation/impact_screen.dart';
import '../../../../shared/services/interaction_service.dart';

class StandaloneExploreArticleScreen extends StatelessWidget {
  const StandaloneExploreArticleScreen({
    required this.article,
    required this.isBookmarked,
    required this.onBookmarkTap,
    super.key,
  });

  final ApiArticle article;
  final bool isBookmarked;
  final VoidCallback onBookmarkTap;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.canvas,
      body: SafeArea(
        child: Stack(
          children: [
            ExploreArticlePage(
              article: article,
              articleIndex: 0,
              total: 1,
              isBookmarked: isBookmarked,
              onBookmarkTap: onBookmarkTap,
              onSwipeUp: () {}, // No-op since it's standalone
              isVisible: true,
            ),
            Positioned(
              top: 16,
              left: 16,
              child: GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: context.colors.card,
                    shape: BoxShape.circle,
                    border: Border.all(color: context.colors.strokeLight, width: 1.5),
                    boxShadow: [
                      BoxShadow(
                        color: context.colors.ink.withValues(alpha: 0.05),
                        blurRadius: 8,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Icon(
                      Icons.arrow_back_rounded,
                      color: context.colors.ink,
                      size: 22,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ExploreArticlePage extends ConsumerStatefulWidget {
  const ExploreArticlePage({
    required this.article,
    required this.articleIndex,
    required this.total,
    required this.isBookmarked,
    required this.onBookmarkTap,
    required this.onSwipeUp,
    required this.isVisible,
    super.key,
  });

  final ApiArticle article;
  final int articleIndex;
  final int total;
  final bool isBookmarked;
  final bool isVisible;
  final VoidCallback onBookmarkTap;
  final VoidCallback onSwipeUp;

  @override
  ConsumerState<ExploreArticlePage> createState() => _ExploreArticlePageState();
}

class _ExploreArticlePageState extends ConsumerState<ExploreArticlePage> with SingleTickerProviderStateMixin {
  final GlobalKey _cardKey = GlobalKey();
  DateTime? _visibleStartTime;
  late AnimationController _flipController;
  late Animation<double> _flipAnimation;

  @override
  void initState() {
    super.initState();
    _flipController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _flipAnimation = Tween<double>(begin: 0, end: math.pi).animate(
      CurvedAnimation(parent: _flipController, curve: Curves.easeInOut),
    );
    if (widget.isVisible) {
      _visibleStartTime = DateTime.now();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(interactionServiceProvider).recordView(widget.article.id);
      });
    }
  }

  @override
  void didUpdateWidget(ExploreArticlePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isVisible && !oldWidget.isVisible) {
      _visibleStartTime = DateTime.now();
      ref.read(interactionServiceProvider).recordView(widget.article.id);
    } else if (!widget.isVisible && oldWidget.isVisible) {
      _recordTime();
    }
  }

  @override
  void dispose() {
    if (widget.isVisible) {
      _recordTime();
    }
    _flipController.dispose();
    super.dispose();
  }

  void _recordTime() {
    if (_visibleStartTime != null) {
      final seconds = DateTime.now().difference(_visibleStartTime!).inSeconds.toDouble();
      if (seconds > 0) {
        ref.read(interactionServiceProvider).recordRead(widget.article.id, readTimeSeconds: seconds);
      }
      _visibleStartTime = null;
    }
  }

  Future<void> _shareCardAsImage() async {
    await NezStoryShareSheet.show(context, article: widget.article);
  }

  void _showCardMenu(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: context.colors.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: EdgeInsets.only(top: 12, bottom: 8),
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: context.colors.muted.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            _MenuOption(
              icon: Icons.flag_outlined,
              label: 'Report this news',
              onTap: () {
                Navigator.pop(context);
                ref.read(hiddenArticlesProvider.notifier).hide(widget.article.id);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Thanks for your report.',
                      style: NezTextStyle.body(
                        color: Colors.white,
                        fontSize: 14,
                      ),
                    ),
                    backgroundColor: context.colors.ink,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    duration: const Duration(seconds: 2),
                  ),
                );
              },
            ),
            _MenuOption(
              icon: Icons.block_outlined,
              label: 'Not interested in this',
              onTap: () {
                Navigator.pop(context);
                ref.read(hiddenArticlesProvider.notifier).hide(widget.article.id);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'We\'ll show you less of this.',
                      style: NezTextStyle.body(
                        color: Colors.white,
                        fontSize: 14,
                      ),
                    ),
                    backgroundColor: context.colors.ink,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    duration: const Duration(seconds: 2),
                  ),
                );
              },
            ),
            SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        if (_flipController.isDismissed) {
          _flipController.forward();
        } else {
          _flipController.reverse();
        }
      },
      child: AnimatedBuilder(
        animation: _flipAnimation,
        builder: (context, child) {
          final isBack = _flipAnimation.value > math.pi / 2;
          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.001)
              ..rotateY(_flipAnimation.value),
            child: isBack
                ? Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.identity()..rotateY(math.pi),
                    child: _buildBackSide(context),
                  )
                : _buildFrontSide(context),
          );
        },
      ),
    );
  }

  Widget _buildFrontSide(BuildContext context) {
    final imageUrl = (widget.article.imageUrl?.trim().isNotEmpty ?? false)
        ? widget.article.imageUrl!.trim()
        : null;

    return RepaintBoundary(
      key: _cardKey,
      child: ColoredBox(
        color: context.colors.canvas,
        child: Padding(
          padding: EdgeInsets.fromLTRB(0, 0, 24, 8),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: 420),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  NezCard(
                    padding: EdgeInsets.fromLTRB(16, 12, 16, 10),
                    color: context.colors.card,
                    border: Border.all(color: context.colors.strokeLight, width: 1.5),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            if (widget.article.category != null &&
                                widget.article.category!.isNotEmpty) ...[
                              Icon(
                                _getCategoryIcon(widget.article.category!),
                                size: 16,
                                color: context.colors.ink,
                              ),
                              SizedBox(width: 6),
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: context.colors.ink.withValues(alpha: 0.08),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  '#${widget.article.category}',
                                  style: NezTextStyle.chipLabel(
                                    fontSize: 11,
                                    color: context.colors.ink,
                                  ),
                                ),
                              ),
                            ],
                            Spacer(),
                            GestureDetector(
                              onTap: () => _showCardMenu(context),
                              behavior: HitTestBehavior.opaque,
                              child: SizedBox(
                                width: 36,
                                height: 36,
                                child: Center(
                                  child: Icon(
                                    Icons.more_vert_rounded,
                                    size: 22,
                                    color: context.colors.muted,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 6),
                        IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Container(width: 3.5, color: context.colors.ink),
                              SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  widget.article.title.replaceAll(RegExp(r'\s+'), ' ').trim(),
                                  style: NezTextStyle.displayLarge(
                                    fontSize: widget.article.title.length > 120
                                        ? 16.0
                                        : (widget.article.title.length > 70 ? 17.5 : 19.5),
                                  ).copyWith(height: 1.2),
                                  softWrap: true,
                                  maxLines: 6,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (imageUrl != null) ...[
                          SizedBox(height: 8),
                          GestureDetector(
                            onTap: () => showFullScreenImage(context, imageUrl),
                            child: Hero(
                              tag: imageUrl,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: SizedBox(
                                  width: double.infinity,
                                  height: 112,
                                  child: Image.network(
                                    imageUrl,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, _, _) => Container(
                                      color: context.colors.canvas,
                                      alignment: Alignment.center,
                                      child: Icon(
                                        Icons.image_not_supported_rounded,
                                        size: 24,
                                        color: context.colors.muted.withValues(
                                          alpha: 0.45,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                        SizedBox(height: 8),
                        Row(
                          children: [
                            Text(
                              widget.article.timeAgo,
                              style: NezTextStyle.subtitle(fontSize: 11),
                            ),
                            SizedBox(width: 16),
                            Flexible(
                              child: GestureDetector(
                                onTap: () async {
                                  if ((widget.article.articleUrl ?? '').isNotEmpty) {
                                    final uri = Uri.parse(widget.article.articleUrl!);
                                    if (await canLaunchUrl(uri)) {
                                      await launchUrl(uri);
                                    }
                                  }
                                },
                                child: Text(
                                  'Source - ${widget.article.source ?? ''}',
                                  style: NezTextStyle.subtitle(fontSize: 11).copyWith(
                                    decoration: TextDecoration.underline,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 8),
                        Row(
                          children: [
                            _ActionIconButton(
                              icon: Icons.share_rounded,
                              onTap: _shareCardAsImage,
                            ),
                            SizedBox(width: 8),
                            _BookmarkButton(
                              isBookmarked: widget.isBookmarked,
                              onTap: widget.onBookmarkTap,
                            ),
                            SizedBox(width: 8),
                            _AiChatButton(
                              onTap: () => showNewsAiChat(
                                context,
                                articleId: widget.article.id,
                                articleTitle: widget.article.title,
                              ),
                            ),
                            Spacer(),
                            GestureDetector(
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => ImpactScreen(
                                      article: widget.article,
                                      articleIndex: widget.articleIndex,
                                    ),
                                  ),
                                );
                              },
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: context.colors.coral,
                                  borderRadius: BorderRadius.circular(40),
                                  border: Border.all(
                                    color: context.colors.strokeInk,
                                    width: 1.5,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: context.colors.coralGlow,
                                      blurRadius: 12,
                                      offset: Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'Insights',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (widget.articleIndex < widget.total - 1)
                          Padding(
                            padding: EdgeInsets.only(top: 6),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                GestureDetector(
                                  onTap: widget.onSwipeUp,
                                  behavior: HitTestBehavior.opaque,
                                  child: Row(
                                    children: [
                                      Text(
                                        'swipe up',
                                        style:
                                            NezTextStyle.subtitle(fontSize: 11),
                                      ),
                                      SizedBox(width: 4),
                                      Icon(
                                        Icons.keyboard_arrow_up_rounded,
                                        size: 16,
                                        color: context.colors.muted,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBackSide(BuildContext context) {
    final overview = widget.article.overview?.trim() ?? 'No overview available.';
    return ColoredBox(
      color: context.colors.canvas,
      child: Padding(
        padding: EdgeInsets.fromLTRB(0, 0, 24, 20),
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 420),
            child: NezCard(
              padding: EdgeInsets.all(0),
              color: context.colors.card,
              border: Border.all(color: context.colors.strokeLight, width: 1.5),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: EdgeInsets.fromLTRB(18, 14, 18, 12),
                    decoration: BoxDecoration(
                      color: context.colors.ink,
                      borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.article_rounded, size: 16, color: context.colors.canvas),
                        SizedBox(width: 10),
                        Text(
                          'OVERVIEW',
                          style: NezTextStyle.eyebrow(color: context.colors.canvas.withValues(alpha: 0.9), fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                  Flexible(
                    child: SingleChildScrollView(
                      physics: BouncingScrollPhysics(),
                      child: Padding(
                        padding: EdgeInsets.all(24.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.article.title,
                              style: NezTextStyle.displayLarge(fontSize: 22).copyWith(height: 1.2),
                            ),
                            SizedBox(height: 16),
                            Text(
                              overview,
                              style: NezTextStyle.body(fontSize: 16).copyWith(height: 1.6),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  IconData _getCategoryIcon(String category) {
    final cat = category.trim().toLowerCase();
    switch (cat) {
      case 'maharashtra':
        return Icons.location_city_rounded;
      case 'laws':
        return Icons.gavel_rounded;
      case 'business':
        return Icons.business_center_rounded;
      case 'technology':
        return Icons.computer_rounded;
      case 'money':
        return Icons.currency_rupee_rounded;
      case 'society':
        return Icons.groups_rounded;
      case 'global':
        return Icons.public_rounded;
      case 'environment':
        return Icons.eco_rounded;
      case 'career':
        return Icons.work_rounded;
      case 'social':
        return Icons.people_rounded;
      case 'education':
        return Icons.school_rounded;
      default:
        return Icons.article_rounded;
    }
  }
}

class _MenuOption extends StatelessWidget {
  const _MenuOption({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        child: Row(
          children: [
            Icon(icon, size: 22, color: context.colors.ink),
            SizedBox(width: 16),
            Text(
              label,
              style: NezTextStyle.body(fontSize: 15),
            ),
          ],
        ),
      ),
    );
  }
}

class _BookmarkButton extends StatelessWidget {
  const _BookmarkButton({required this.isBookmarked, required this.onTap});

  final bool isBookmarked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: isBookmarked ? context.colors.ink : Colors.transparent,
          border: Border.all(color: context.colors.strokeLight, width: 1.5),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: Icon(
            isBookmarked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
            size: 20,
            color: isBookmarked ? context.colors.yellow : context.colors.ink,
          ),
        ),
      ),
    );
  }
}

class _ActionIconButton extends StatelessWidget {
  const _ActionIconButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          border: Border.all(color: context.colors.strokeLight, width: 1.5),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: Icon(
            icon,
            size: 20,
            color: context.colors.ink,
          ),
        ),
      ),
    );
  }
}

class _AiChatButton extends StatelessWidget {
  const _AiChatButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: context.colors.lavender,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: context.colors.strokeInk,
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: context.colors.lavenderGlow,
              blurRadius: 8,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Icon(
          Icons.auto_awesome_rounded,
          color: Colors.white,
          size: 18,
        ),
      ),
    );
  }
}
