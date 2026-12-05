import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/providers/bookmarks_provider.dart';
import '../../../../core/theme/nez_colors.dart';
import '../../../../core/theme/nez_typography.dart';
import '../../../../shared/widgets/nez_bouncy_button.dart';
import '../../../impact/presentation/impact_screen.dart';
import '../../data/feed_provider.dart';
import '../../../../shared/widgets/full_screen_image_viewer.dart';
import '../../../../shared/widgets/nez_story_share_sheet.dart';
import '../../../../shared/widgets/news_ai_chat_sheet.dart';

/// Nez editorial headline card — cream canvas, yellow accentbar, coral CTA.
/// Designed to match the retro-bold Nez auth design system.
class NezHomeHeadlineCard extends ConsumerStatefulWidget {
  const NezHomeHeadlineCard({
    required this.article,
    required this.index,
    required this.total,
    super.key,
  });

  final ApiArticle article;
  final int index;
  final int total;

  @override
  ConsumerState<NezHomeHeadlineCard> createState() =>
      _NezHomeHeadlineCardState();
}

class _NezHomeHeadlineCardState extends ConsumerState<NezHomeHeadlineCard> with SingleTickerProviderStateMixin {
  bool _pressed = false;
  final GlobalKey _cardKey = GlobalKey();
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
  }

  @override
  void dispose() {
    _flipController.dispose();
    super.dispose();
  }

  Future<void> _shareCardAsImage() async {
    await NezStoryShareSheet.show(context, article: widget.article);
  }

  String _getTimeAgo(DateTime? date) {
    if (date == null) return '';
    final diff = DateTime.now().difference(date);
    if (diff.inDays > 0) return '${diff.inDays}d ago';
    if (diff.inHours > 0) return '${diff.inHours}h ago';
    if (diff.inMinutes > 0) return '${diff.inMinutes}m ago';
    return 'Just now';
  }

  IconData _getCategoryIcon(String? category) {
    if (category == null) return Icons.newspaper_rounded;
    final cat = category.toLowerCase();
    if (cat.contains('tech')) return Icons.computer_rounded;
    if (cat.contains('business')) return Icons.business_center_rounded;
    if (cat.contains('finance') || cat.contains('money')) {
      return Icons.currency_rupee_rounded;
    }
    if (cat.contains('law')) return Icons.gavel_rounded;
    if (cat.contains('society') || cat.contains('social')) {
      return Icons.groups_rounded;
    }
    if (cat.contains('global') || cat.contains('world')) {
      return Icons.public_rounded;
    }
    if (cat.contains('edu')) return Icons.school_rounded;
    if (cat.contains('health')) return Icons.favorite_rounded;
    if (cat.contains('environment') || cat.contains('climate')) {
      return Icons.eco_rounded;
    }
    return Icons.newspaper_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final bookmarks = ref.watch(bookmarksProvider);
    final isBookmarked = bookmarks.contains(widget.article.id);
    final timeAgo = _getTimeAgo(widget.article.publishedAt);
    final source = (widget.article.source?.trim().isNotEmpty ?? false)
        ? widget.article.source!.trim()
        : 'Nez Wire';
    final imageUrl = (widget.article.imageUrl?.trim().isNotEmpty ?? false)
        ? widget.article.imageUrl!.trim()
        : null;

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: () {
        if (_flipController.isDismissed) {
          _flipController.forward();
        } else {
          _flipController.reverse();
        }
      },
      child: AnimatedScale(
        scale: _pressed ? 0.98 : 1.0,
        duration: const Duration(milliseconds: 120),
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
                  : _buildFrontSide(context, isBookmarked, timeAgo, source, imageUrl),
            );
          },
        ),
      ),
    );
  }

  Widget _buildFrontSide(BuildContext context, bool isBookmarked, String timeAgo, String source, String? imageUrl) {
    return RepaintBoundary(
      key: _cardKey,
      child: ColoredBox(
        color: context.colors.canvas,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 2, 12, 10),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                decoration: BoxDecoration(
                  color: context.colors.card,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: context.colors.strokeLight, width: 1.8),
                  boxShadow: [
                    BoxShadow(
                      color: context.colors.ink.withValues(alpha: 0.08),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                    BoxShadow(
                      color: context.colors.ink.withValues(alpha: 0.10),
                      blurRadius: 0,
                      offset: const Offset(6, 6),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── Card header band ──────────────────────────────────────
                      Container(
                        padding: const EdgeInsets.fromLTRB(14, 10, 14, 9),
                        decoration: BoxDecoration(
                          color: context.colors.ink,
                        ),
                        child: Row(
                          children: [
                            // Category icon circle
                            Container(
                              width: 26,
                              height: 26,
                              decoration: BoxDecoration(
                                color: context.colors.yellow,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                _getCategoryIcon(widget.article.category),
                                size: 13,
                                color: Colors.black87,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                (widget.article.category?.toUpperCase() ?? 'NEWS'),
                                style: NezTextStyle.eyebrow(
                                  color: context.colors.canvas.withValues(alpha: 0.9),
                                  fontSize: 10.5,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const Spacer(),
                            // Index badge
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: context.colors.coral,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                '${widget.index + 1}/${widget.total}',
                                style: NezTextStyle.chipLabel(
                                  fontSize: 9.5,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      // ── Card body ─────────────────────────────────────────────
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Title with yellow accent bar (Dynamic scale & full headline visibility)
                              Builder(
                                builder: (context) {
                                  final cleanTitle = widget.article.title.replaceAll(RegExp(r'\s+'), ' ').trim();
                                  final titleLen = cleanTitle.length;
                                  final double titleSize = titleLen > 120
                                      ? 14.5
                                      : (titleLen > 75 ? 16.0 : 17.5);
                                  return IntrinsicHeight(
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.stretch,
                                      children: [
                                        Container(
                                          width: 4,
                                          decoration: BoxDecoration(
                                            color: context.colors.yellow,
                                            borderRadius: BorderRadius.circular(2),
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Text(
                                            cleanTitle,
                                            style: NezTextStyle.displayLarge(
                                              fontSize: titleSize,
                                            ).copyWith(height: 1.2),
                                            softWrap: true,
                                            maxLines: 4,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                              // Article image (if available) or overview snippet
                              if (imageUrl != null) ...[
                                const SizedBox(height: 10),
                                Builder(
                                  builder: (context) {
                                    final titleLen = widget.article.title.length;
                                    final double imgHeight = titleLen > 110 ? 122.0 : (titleLen > 70 ? 134.0 : 144.0);
                                    return GestureDetector(
                                      onTap: () => showFullScreenImage(context, imageUrl),
                                      child: Hero(
                                        tag: imageUrl,
                                        child: ClipRRect(
                                          borderRadius: BorderRadius.circular(12),
                                          child: SizedBox(
                                            width: double.infinity,
                                            height: imgHeight,
                                            child: Image.network(
                                              imageUrl,
                                              fit: BoxFit.cover,
                                              errorBuilder: (_, _, _) => Container(
                                                color: context.colors.strokeLight,
                                                alignment: Alignment.center,
                                                child: Icon(
                                                  Icons.image_not_supported_rounded,
                                                  color: context.colors.muted,
                                                  size: 24,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ] else if (widget.article.overview != null && widget.article.overview!.trim().isNotEmpty) ...[
                                const SizedBox(height: 10),
                                Text(
                                  widget.article.overview!.trim(),
                                  style: NezTextStyle.body(
                                    fontSize: 13,
                                    color: context.colors.muted,
                                  ).copyWith(height: 1.35),
                                  maxLines: 4,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                              const SizedBox(height: 8),
                              // Meta row: time + source
                              Row(
                                children: [
                                  if (timeAgo.isNotEmpty) ...[
                                    Icon(
                                      Icons.access_time_rounded,
                                      size: 12,
                                      color: context.colors.muted,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      timeAgo,
                                      style: NezTextStyle.bodySmall(
                                        color: context.colors.muted,
                                        fontSize: 11,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                  ],
                                  Icon(
                                    Icons.newspaper_rounded,
                                    size: 12,
                                    color: context.colors.muted,
                                  ),
                                  const SizedBox(width: 4),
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
                                        source,
                                        style: NezTextStyle.bodySmall(
                                          color: context.colors.muted,
                                          fontSize: 11,
                                        ).copyWith(decoration: TextDecoration.underline),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Container(
                                height: 1.2,
                                color: context.colors.strokeLight,
                              ),
                              const Spacer(),
                              // ── Action row ───────────────────────────────────
                              Row(
                                children: [
                                  // Share button
                                  _CardIconButton(
                                    icon: Icons.share_rounded,
                                    onTap: _shareCardAsImage,
                                  ),
                                  SizedBox(width: 10),
                                  // Bookmark button
                                  _CardIconButton(
                                    icon: isBookmarked
                                        ? Icons.bookmark_rounded
                                        : Icons.bookmark_border_rounded,
                                    active: isBookmarked,
                                    onTap: () => ref
                                        .read(bookmarkedArticlesProvider.notifier)
                                        .toggle(widget.article),
                                  ),
                                  SizedBox(width: 10),
                                  _AiChatButton(
                                    onTap: () => showNewsAiChat(
                                      context,
                                      articleId: widget.article.id,
                                      articleTitle: widget.article.title,
                                    ),
                                  ),
                                  SizedBox(width: 10),
                                  // See the Impact CTA
                                  Expanded(
                                    child: NezBouncyButton(
                                      onTap: () {
                                        Navigator.of(context).push(
                                          MaterialPageRoute(
                                            builder: (_) => ImpactScreen(
                                              article: widget.article,
                                              articleIndex: widget.index,
                                            ),
                                          ),
                                        );
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 14, vertical: 10.5),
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
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Text(
                                              'Insights',
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 14,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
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
              ),
            ],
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
        padding: EdgeInsets.fromLTRB(12, 4, 12, 28),
        child: Container(
          decoration: BoxDecoration(
            color: context.colors.card,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: context.colors.strokeLight, width: 1.8),
            boxShadow: [
              BoxShadow(
                color: context.colors.ink.withValues(alpha: 0.08),
                blurRadius: 20,
                offset: Offset(0, 8),
              ),
              BoxShadow(
                color: context.colors.ink.withValues(alpha: 0.10),
                blurRadius: 0,
                offset: Offset(6, 6),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: EdgeInsets.fromLTRB(18, 14, 18, 12),
                  decoration: BoxDecoration(color: context.colors.ink),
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
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.all(24.0),
                    child: SingleChildScrollView(
                      physics: BouncingScrollPhysics(),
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
                          SizedBox(height: 24),
                          NezBouncyButton(
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => ImpactScreen(
                                    article: widget.article,
                                    articleIndex: widget.index,
                                  ),
                                ),
                              );
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                              decoration: BoxDecoration(
                                color: context.colors.coral,
                                borderRadius: BorderRadius.circular(40),
                                boxShadow: [
                                  BoxShadow(
                                    color: context.colors.coralGlow,
                                    blurRadius: 10,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'Deep Insights',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                  SizedBox(width: 6),
                                  Icon(Icons.arrow_forward_rounded, size: 16, color: Colors.white),
                                ],
                              ),
                            ),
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
    );
  }
}

class _CardIconButton extends StatelessWidget {
  const _CardIconButton({
    required this.icon,
    required this.onTap,
    this.active = false,
  });

  final IconData icon;
  final VoidCallback onTap;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return NezBouncyButton(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: 46,
        height: 46,
        decoration: BoxDecoration(
          color: active ? context.colors.ink : context.colors.canvas,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: active ? context.colors.ink : context.colors.strokeLight,
            width: 1.5,
          ),
        ),
        child: Icon(
          icon,
          color: active ? context.colors.yellow : context.colors.muted,
          size: 20,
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
    return NezBouncyButton(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: 46,
        height: 46,
        decoration: BoxDecoration(
          color: context.colors.lavender,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: context.colors.strokeInk,
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: context.colors.lavenderGlow,
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Icon(
          Icons.auto_awesome_rounded,
          color: Colors.white,
          size: 20,
        ),
      ),
    );
  }
}
