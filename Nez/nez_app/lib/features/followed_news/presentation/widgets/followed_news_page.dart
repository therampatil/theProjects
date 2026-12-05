import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/hidden_articles_provider.dart';
import '../../../../core/theme/nez_colors.dart';
import '../../../../core/theme/nez_typography.dart';
import '../../../../shared/widgets/nez_card.dart';
import '../../../feed/data/feed_provider.dart';
import '../../../impact/presentation/impact_screen.dart';
import '../../../../shared/widgets/nez_story_share_sheet.dart';

class FollowedNewsPage extends ConsumerWidget {
  const FollowedNewsPage({
    required this.article,
    required this.articleIndex,
    required this.total,
    required this.updateProgressLabel,
    required this.isBookmarked,
    required this.onBookmarkTap,
    super.key,
  });

  final ApiArticle article;
  final int articleIndex;
  final int total;
  final String updateProgressLabel;
  final bool isBookmarked;
  final VoidCallback onBookmarkTap;

  bool _isNewUpdate(ApiArticle article) {
    if (article.publishedAt == null) return false;
    final diff = DateTime.now().difference(article.publishedAt!.toLocal());
    return diff.inHours <= 6;
  }

  void _showCardMenu(BuildContext context, WidgetRef ref) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: context.colors.canvas,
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
                ref.read(hiddenArticlesProvider.notifier).hide(article.id);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Thanks for your report.',
                      style: NezTextStyle.body(color: context.colors.canvas, fontSize: 14),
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
                ref.read(hiddenArticlesProvider.notifier).hide(article.id);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      "We'll show you less of this.",
                      style: NezTextStyle.body(color: context.colors.canvas, fontSize: 14),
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
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: EdgeInsets.fromLTRB(0, 0, 24, 20),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 420),
          child: NezCard(
            padding: EdgeInsets.fromLTRB(20, 18, 20, 18),
            color: context.colors.card,
            border: Border.all(color: context.colors.strokeLight, width: 1.5),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // ── Top row: more menu ─────────────────────────────────────
                Row(
                  children: [
                    Spacer(),
                    GestureDetector(
                      onTap: () => _showCardMenu(context, ref),
                      behavior: HitTestBehavior.opaque,
                      child: SizedBox(
                        width: 38,
                        height: 38,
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
                SizedBox(height: 10),

                // ── Badges row: NEW UPDATE + category ─────────────────────
                Row(
                  children: [
                    if (_isNewUpdate(article))
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: context.colors.coral,
                          borderRadius: BorderRadius.circular(40),
                          border: Border.all(
                            color: context.colors.strokeInk,
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                              ),
                            ),
                            SizedBox(width: 6),
                            Text(
                              'NEW · ${article.timeAgo.toUpperCase()}',
                              style: NezTextStyle.chipLabel(
                                fontSize: 10,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    if (_isNewUpdate(article) &&
                        article.category != null &&
                        article.category!.isNotEmpty)
                      SizedBox(width: 8),
                    if (article.category != null && article.category!.isNotEmpty)
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: context.colors.ink.withValues(alpha: 0.07),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: context.colors.strokeLight,
                            width: 1,
                          ),
                        ),
                        child: Text(
                          '#${article.category}',
                          style: NezTextStyle.chipLabel(
                            fontSize: 11,
                            color: context.colors.ink,
                          ),
                        ),
                      ),
                  ],
                ),
                SizedBox(height: 14),

                // ── Title with ink accent bar ──────────────────────────────
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(width: 3.5, color: context.colors.ink),
                      SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          article.title,
                          style: NezTextStyle.displayLarge(fontSize: 22)
                              .copyWith(height: 1.2),
                          softWrap: true,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 14),

                // ── Overview snippet ──────────────────────────────────────
                if (article.overview != null && article.overview!.isNotEmpty)
                  Text(
                    article.overview!,
                    style: NezTextStyle.subtitle(fontSize: 14),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    softWrap: true,
                  ),
                if (article.overview != null && article.overview!.isNotEmpty)
                  SizedBox(height: 14),

                // ── Update progress + source row ──────────────────────────
                Text(
                  updateProgressLabel,
                  style: NezTextStyle.subtitle(fontSize: 11),
                ),
                SizedBox(height: 8),
                Row(
                  children: [
                    Text(
                      article.timeAgo,
                      style: NezTextStyle.subtitle(fontSize: 12),
                    ),
                    SizedBox(width: 14),
                    Flexible(
                      child: Text(
                        'Source - ${article.source ?? ''}',
                        style: NezTextStyle.subtitle(fontSize: 12),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 18),

                // ── Action row ────────────────────────────────────────────
                Row(
                  children: [
                    _ActionIconButton(
                      icon: Icons.share_rounded,
                      onTap: () {
                        NezStoryShareSheet.show(context, article: article);
                      },
                    ),
                    SizedBox(width: 8),
                    _BookmarkButton(
                      isBookmarked: isBookmarked,
                      onTap: onBookmarkTap,
                    ),
                    Spacer(),
                    GestureDetector(
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => ImpactScreen(
                              article: article,
                              articleIndex: articleIndex,
                            ),
                          ),
                        );
                      },
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 16,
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
                              blurRadius: 10,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Read Full',
                              style: NezTextStyle.button(fontSize: 12),
                            ),
                            SizedBox(width: 6),
                            Icon(
                              Icons.arrow_forward_rounded,
                              size: 13,
                              color: Colors.white,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

                // ── Swipe hint ────────────────────────────────────────────
                if (articleIndex < total - 1)
                  Padding(
                    padding: EdgeInsets.only(top: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          'swipe up',
                          style: NezTextStyle.subtitle(fontSize: 11),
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
        ),
      ),
    );
  }
}

// ── Menu Option ────────────────────────────────────────────────────────────────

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
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: context.colors.card,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: context.colors.strokeLight, width: 1.5),
              ),
              child: Icon(icon, size: 20, color: context.colors.ink),
            ),
            SizedBox(width: 16),
            Text(label, style: NezTextStyle.body(fontSize: 15)),
          ],
        ),
      ),
    );
  }
}

// ── Bookmark Button ────────────────────────────────────────────────────────────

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

// ── Action Icon Button ─────────────────────────────────────────────────────────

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
