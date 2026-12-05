import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/theme/nez_colors.dart';
import '../../../../core/theme/nez_typography.dart';
import '../../../../shared/widgets/news_ai_chat_sheet.dart';
import '../data/daily_models.dart';

class DailyStoryDetailScreen extends StatelessWidget {
  final DailyStory story;

  const DailyStoryDetailScreen({
    super.key,
    required this.story,
  });

  void _shareStory() {
    final text = '${story.title}\n\nRead today\'s personalized story on Nez 👇\n${story.url ?? ''}';
    Share.share(text);
  }

  Future<void> _openOriginalSource() async {
    if (story.url != null) {
      final uri = Uri.parse(story.url!);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.inAppBrowserView);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final overviewText = story.overview ?? '';

    return Scaffold(
      backgroundColor: context.colors.canvas,
      appBar: AppBar(
        backgroundColor: context.colors.canvas,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: context.colors.ink, size: 20),
          onPressed: () => Navigator.of(context).pop(),
          tooltip: 'Back',
        ),
        title: Text(
          'PERSONALIZED STORY',
          style: NezTextStyle.eyebrow(color: context.colors.ink, fontSize: 11).copyWith(
            fontWeight: FontWeight.w900,
            letterSpacing: 1.2,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Icons.share_outlined, color: context.colors.ink, size: 20),
            onPressed: _shareStory,
            tooltip: 'Share Story',
          ),
          if (story.url != null)
            IconButton(
              icon: Icon(Icons.open_in_new_rounded, color: context.colors.ink, size: 20),
              onPressed: _openOriginalSource,
              tooltip: 'Original Source',
            ),
          SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              physics: BouncingScrollPhysics(),
              padding: EdgeInsets.fromLTRB(18, 12, 18, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Category & Source Eyebrow ───────────────────────────
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: context.colors.coral.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          story.category.toUpperCase(),
                          style: NezTextStyle.eyebrow(color: context.colors.coral, fontSize: 10).copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Text(
                        '${story.source ?? "Nez Desk"} • ${story.readTimeMinutes} min read',
                        style: NezTextStyle.eyebrow(color: context.colors.muted, fontSize: 10),
                      ),
                    ],
                  ),

                  SizedBox(height: 14),

                  // ── Story Headline ──────────────────────────────────────
                  Text(
                    story.title,
                    style: NezTextStyle.displayLarge(fontSize: 24).copyWith(
                      height: 1.25,
                    ),
                  ),

                  SizedBox(height: 14),

                  // ── Cover Image Frame (if present) ──────────────────────
                  if (story.imageUrl != null) ...[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: AspectRatio(
                        aspectRatio: 16 / 9,
                        child: Image.network(
                          story.imageUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => SizedBox.shrink(),
                        ),
                      ),
                    ),
                    SizedBox(height: 18),
                  ],

                  // ── Story Overview Paragraph ────────────────────────────
                  if (overviewText.isNotEmpty)
                    Text(
                      overviewText,
                      style: NezTextStyle.body(color: context.colors.ink, fontSize: 15).copyWith(
                        height: 1.6,
                      ),
                    ),

                  SizedBox(height: 20),

                  // ── Executive Summary Callout Box ───────────────────────
                  if (story.keyTakeaways.isNotEmpty) ...[
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: context.colors.card,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: context.colors.strokeLight, width: 1.2),
                        boxShadow: [
                          BoxShadow(
                            color: context.colors.ink.withValues(alpha: 0.03),
                            blurRadius: 10,
                            offset: Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.auto_awesome_rounded, size: 16, color: context.colors.coral),
                              SizedBox(width: 8),
                              Text(
                                'KEY TAKEAWAYS & ANALYSIS',
                                style: NezTextStyle.eyebrow(color: context.colors.ink, fontSize: 11).copyWith(
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1.0,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 12),
                          Divider(height: 1, color: context.colors.strokeLight),
                          SizedBox(height: 12),
                          ...story.keyTakeaways.map(
                            (bullet) => Padding(
                              padding: EdgeInsets.only(bottom: 8),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('• ', style: TextStyle(color: context.colors.coral, fontSize: 14, fontWeight: FontWeight.bold)),
                                  Expanded(
                                    child: Text(
                                      bullet,
                                      style: NezTextStyle.body(color: context.colors.ink, fontSize: 13.5).copyWith(
                                        height: 1.45,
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
                    SizedBox(height: 24),
                  ],
                ],
              ),
            ),
          ),

          // ── Bottom Fixed Action Dock ────────────────────────────────────
          Container(
            padding: EdgeInsets.fromLTRB(16, 12, 16, 16),
            decoration: BoxDecoration(
              color: context.colors.card,
              border: Border(
                top: BorderSide(color: context.colors.strokeLight, width: 1.0),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      showNewsAiChat(
                        context,
                        articleId: story.id,
                        articleTitle: story.title,
                      );
                    },
                    icon: Icon(Icons.auto_awesome_rounded, size: 18, color: Colors.white),
                    label: Text('ASK NEZ AI ABOUT THIS STORY'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: context.colors.coral,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      textStyle: NezTextStyle.eyebrow(color: Colors.white, fontSize: 11).copyWith(
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 10),
                IconButton(
                  onPressed: _shareStory,
                  icon: Icon(Icons.share_outlined, size: 20, color: context.colors.ink),
                  style: IconButton.styleFrom(
                    backgroundColor: context.colors.canvas,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(color: context.colors.strokeLight),
                    ),
                    padding: EdgeInsets.all(12),
                  ),
                  tooltip: 'Share Story',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
