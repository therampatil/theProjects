import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/providers/hidden_articles_provider.dart';
import '../../../../shared/widgets/nez_card.dart';
import '../../../impact/presentation/impact_screen.dart';
import '../../../notifications/providers/notifications_provider.dart';
import '../../data/feed_provider.dart';

class LegacyHomeArticlePage extends ConsumerWidget {
  const LegacyHomeArticlePage({
    required this.article,
    required this.articleIndex,
    required this.total,
    required this.isBookmarked,
    required this.onBookmarkTap,
    required this.onSwipeUp,
    super.key,
  });

  final ApiArticle article;
  final int articleIndex;
  final int total;
  final bool isBookmarked;
  final VoidCallback onBookmarkTap;
  final VoidCallback onSwipeUp;

  void _showCardMenu(BuildContext context, WidgetRef ref) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.card,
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
                  color: AppColors.textSecondary.withValues(alpha: 0.3),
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
                      style: AppTextStyles.bodySmall,
                    ),
                    backgroundColor: AppColors.textPrimary,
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
                ref
                    .read(notificationsProvider.notifier)
                    .deleteByDeepLink('/article/${article.id}');
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'We\'ll show you less of this.',
                      style: AppTextStyles.bodySmall,
                    ),
                    backgroundColor: AppColors.textPrimary,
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
    final imageUrl = (article.imageUrl?.trim().isNotEmpty ?? false)
        ? article.imageUrl!.trim()
        : null;

    return Padding(
      padding: EdgeInsets.fromLTRB(0, 0, 24, 20),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 420),
          child: NezCard(
            padding: EdgeInsets.fromLTRB(18, 14, 18, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    if (article.category != null &&
                        article.category!.isNotEmpty) ...[
                      Icon(
                        _getCategoryIcon(article.category!),
                        size: 16,
                        color: AppColors.textPrimary,
                      ),
                      SizedBox(width: 6),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.textPrimary.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '#${article.category}',
                          style: AppTextStyles.labelSmall.copyWith(
                            fontSize: 11,
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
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
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8),
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(width: 3.5, color: AppColors.textPrimary),
                      SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          article.title,
                          style: AppTextStyles.displayMedium.copyWith(
                            fontSize: 20,
                            height: 1.2,
                          ),
                          softWrap: true,
                          maxLines: 5,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                if (imageUrl != null) ...[
                  SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: SizedBox(
                      width: double.infinity,
                      height: 128,
                      child: Image.network(
                        imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Container(
                          color: AppColors.backgroundElevated,
                          alignment: Alignment.center,
                          child: Icon(
                            Icons.image_not_supported_rounded,
                            size: 24,
                            color: AppColors.textSecondary.withValues(
                              alpha: 0.45,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
                SizedBox(height: 10),
                Row(
                  children: [
                    Text(
                      article.timeAgo,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                    SizedBox(width: 16),
                    Flexible(
                      child: Text(
                        'Source - ${article.source ?? ''}',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                          fontSize: 11,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10),
                Row(
                  children: [
                    _ActionIconButton(
                      icon: Icons.share_rounded,
                      onTap: () {
                        final deepLink = 'nez://article/${article.id}';
                        final shareText =
                            '${article.title}\n\nRead this on Nez 👇\n$deepLink';
                        Share.share(shareText, subject: article.title);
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
                          horizontal: 14,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.accent,
                          border: Border.all(
                            color: AppColors.accent,
                            width: 1.5,
                          ),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'See the Impact',
                              style: AppTextStyles.labelMedium.copyWith(
                                fontSize: 12,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(width: 6),
                            Icon(
                              Icons.arrow_forward,
                              size: 15,
                              color: Colors.white,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                if (articleIndex < total - 1)
                  Padding(
                    padding: EdgeInsets.only(top: 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        GestureDetector(
                          onTap: onSwipeUp,
                          behavior: HitTestBehavior.opaque,
                          child: Row(
                            children: [
                              Text(
                                'swipe up',
                                style: AppTextStyles.bodySmall.copyWith(
                                  color: AppColors.textSecondary,
                                  fontSize: 11,
                                ),
                              ),
                              SizedBox(width: 4),
                              Icon(
                                Icons.keyboard_arrow_up_rounded,
                                size: 16,
                                color: AppColors.textSecondary,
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
    );
  }
}

IconData _getCategoryIcon(String category) {
  final cat = category.trim().toLowerCase();
  switch (cat) {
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
            Icon(icon, size: 22, color: AppColors.textPrimary),
            SizedBox(width: 16),
            Text(
              label,
              style: AppTextStyles.bodyLarge.copyWith(
                color: AppColors.textPrimary,
              ),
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
          color: isBookmarked ? AppColors.accent : Colors.transparent,
          border: Border.all(color: AppColors.border, width: 1.5),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: Icon(
            isBookmarked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
            size: 20,
            color: isBookmarked ? Colors.white : AppColors.textPrimary,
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
          border: Border.all(color: AppColors.border, width: 1.5),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: Icon(
            icon,
            size: 20,
            color: AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}
