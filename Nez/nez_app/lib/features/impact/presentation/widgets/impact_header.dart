import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/nez_colors.dart';
import '../../../../core/theme/nez_typography.dart';
import '../../../feed/data/feed_provider.dart';

class ImpactHeader extends StatelessWidget {
  const ImpactHeader({required this.article, super.key});

  final ApiArticle article;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: () {
                  if (Navigator.of(context).canPop()) {
                    Navigator.of(context).pop();
                  } else {
                    context.go('/home');
                  }
                },
                behavior: HitTestBehavior.opaque,
                child: Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: context.colors.card,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                        color: context.colors.strokeLight, width: 1.5),
                  ),
                  child: Center(
                    child: Icon(
                      Icons.arrow_back_rounded,
                      size: 20,
                      color: context.colors.ink,
                    ),
                  ),
                ),
              ),
              Spacer(),
              Image.asset(
                'assets/images/nez_logo.png',
                height: 32,
                fit: BoxFit.contain,
              ),
            ],
          ),
          SizedBox(height: 18),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
          Container(width: 3.5, color: context.colors.ink, height: 60),
                SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        article.title,
                        style: NezTextStyle.displayLarge(
                          fontSize: 20,
                          color: context.colors.ink,
                        ).copyWith(height: 1.3),
                        softWrap: true,
                      ),
                      SizedBox(height: 4),
                      Row(
                        children: [
                          Text(
                            article.timeAgo,
                            style:
                                NezTextStyle.bodySmall(color: context.colors.muted),
                          ),
                          SizedBox(width: 14),
                          Flexible(
                            child: Text(
                              'Source - ${article.source ?? ''}',
                              style: NezTextStyle.bodySmall(
                                  color: context.colors.muted),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
