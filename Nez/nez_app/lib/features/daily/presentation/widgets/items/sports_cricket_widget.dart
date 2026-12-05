import 'package:flutter/material.dart';
import '../../../../../core/theme/nez_colors.dart';
import '../../../../../core/theme/nez_typography.dart';
import '../../../data/daily_widget_models.dart';
import '../widget_detail_modal.dart';

class SportsCricketWidget extends StatelessWidget {
  final DashboardWidget widgetData;
  final Map<String, dynamic>? widgetsContent;
  final VoidCallback? onDelete;

  const SportsCricketWidget({
    super.key,
    required this.widgetData,
    this.widgetsContent,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    if (widgetData.type.name == 'football') {
      final fData = widgetsContent?['football'] as Map<String, dynamic>?;
      final league = fData?['league'] ?? 'Premier League';
      final team1 = fData?['team1'] ?? 'Arsenal';
      final score1 = fData?['score1'] ?? 0;
      final team2 = fData?['team2'] ?? 'Man City';
      final score2 = fData?['score2'] ?? 0;
      final status = fData?['status'] ?? 'LIVE';
      final minute = fData?['minute'] ?? "78'";

      return Container(
        margin: EdgeInsets.only(bottom: 14),
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: context.colors.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: context.colors.strokeLight, width: 1.2),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Icon(Icons.sports_soccer_rounded, size: 18, color: Colors.green),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '$league'.toUpperCase(),
                          style: NezTextStyle.eyebrow(color: context.colors.ink, fontSize: 10).copyWith(fontWeight: FontWeight.bold),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ),
                    ],
                  ),
                ),
                if (onDelete != null) GestureDetector(onTap: onDelete, child: Icon(Icons.close_rounded, size: 16, color: context.colors.muted)),
              ],
            ),
            SizedBox(height: 12),
            InkWell(
              onTap: () {
                WidgetDetailModal.show(
                  context: context,
                  title: '$team1 $score1 - $score2 $team2',
                  category: 'Football Match Score',
                  icon: Icons.sports_soccer_rounded,
                  iconColor: Colors.green,
                  subtitle: '$league • Status: $status ($minute)',
                  body: 'Live match score update for $league: $team1 vs $team2.',
                  keyValues: {
                    team1: "$score1",
                    team2: "$score2",
                    "Status": "$status ($minute)",
                  },
                );
              },
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(color: context.colors.canvas, borderRadius: BorderRadius.circular(12)),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        '$team1 $score1',
                        style: NezTextStyle.displayLarge(fontSize: 13.5),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(color: Colors.green.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(6)),
                      child: Text('$status ($minute)', style: NezTextStyle.bodySmall(fontSize: 10, color: Colors.green).copyWith(fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        '$score2 $team2',
                        style: NezTextStyle.displayLarge(fontSize: 13.5),
                        textAlign: TextAlign.end,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    // Default Cricket Score
    final sportsData = widgetsContent?['sports'] as Map<String, dynamic>?;
    final team1 = sportsData?['team1'] ?? '🇮🇳 INDIA';
    final score1 = sportsData?['score1'] ?? '186/3 (19.4 ov)';
    final team2 = sportsData?['team2'] ?? '🇦🇺 Australia';
    final rawScore2 = sportsData?['score2'] as String?;
    final score2 = (rawScore2 != null && rawScore2.trim().isNotEmpty) ? rawScore2 : 'Yet to bat';
    final statusText = sportsData?['status_text'] ?? 'IND WON BY 7 WKS';
    final isLive = sportsData?['is_live'] ?? false;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.colors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: context.colors.strokeLight, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Icon(Icons.sports_cricket_rounded, size: 18, color: context.colors.coral),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'CRICKET MATCH UPDATE',
                        style: NezTextStyle.eyebrow(color: context.colors.ink, fontSize: 10).copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                    const SizedBox(width: 6),
                    if (isLive)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.redAccent,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 5,
                              height: 5,
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'LIVE',
                              style: NezTextStyle.bodySmall(color: Colors.white, fontSize: 8.5).copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              if (onDelete != null)
                GestureDetector(
                  onTap: onDelete,
                  child: Icon(Icons.close_rounded, size: 16, color: context.colors.muted),
                ),
            ],
          ),
          const SizedBox(height: 12),
          InkWell(
            onTap: () {
              WidgetDetailModal.show(
                context: context,
                title: '$team1 vs $team2',
                category: 'Cricket Match Update',
                icon: Icons.sports_cricket_rounded,
                iconColor: context.colors.coral,
                subtitle: 'Match Status: $statusText',
                body: '$team1 scored $score1. $team2: $score2. Status: $statusText.',
                keyValues: {
                  "Team 1": "$team1: $score1",
                  "Team 2": "$team2: $score2",
                  "Status": statusText,
                  "State": isLive ? "In Progress (Live)" : "Completed",
                },
              );
            },
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: context.colors.canvas,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          team1,
                          style: NezTextStyle.displayLarge(fontSize: 13.5, color: context.colors.ink),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(score1, style: NezTextStyle.displayLarge(fontSize: 13.5, color: context.colors.ink)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          team2,
                          style: NezTextStyle.body(fontSize: 13, color: context.colors.ink),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(score2, style: NezTextStyle.body(fontSize: 13, color: context.colors.muted)),
                    ],
                  ),
                  Divider(height: 16, thickness: 0.5, color: context.colors.strokeLight),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      statusText.toUpperCase(),
                      style: NezTextStyle.bodySmall(fontSize: 10.5, color: context.colors.coral).copyWith(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
