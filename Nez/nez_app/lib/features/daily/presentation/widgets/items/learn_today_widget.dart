import 'package:flutter/material.dart';
import '../../../../../core/theme/nez_colors.dart';
import '../../../../../core/theme/nez_typography.dart';
import '../../../data/daily_widget_models.dart';
import '../widget_detail_modal.dart';

class LearnTodayWidget extends StatelessWidget {
  final DashboardWidget widgetData;
  final Map<String, dynamic>? widgetsContent;
  final VoidCallback? onDelete;

  const LearnTodayWidget({
    super.key,
    required this.widgetData,
    this.widgetsContent,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    if (widgetData.type.name == 'spaceTech') {
      final spaceData = widgetsContent?['space_tech'];
      final rawMission = spaceData?['mission'] as String?;
      final mission = (rawMission != null && rawMission.isNotEmpty && rawMission != 'Loading...')
          ? rawMission
          : 'NISAR Earth Observation Satellite';
      final agency = spaceData?['agency'] ?? 'ISRO / NASA';
      final date = spaceData?['date'] ?? '2025-2026';
      final rawDesc = spaceData?['description'] as String?;
      final desc = (rawDesc != null && rawDesc.isNotEmpty && rawDesc != '--')
          ? rawDesc
          : 'Joint NASA-ISRO mission using advanced dual-frequency radar to map planetary surface changes with unprecedented resolution.';
      final source = spaceData?['source'] ?? 'ISRO / NASA';
      final url = spaceData?['url'];
      
      return _buildContainer(
        context: context,
        icon: Icons.rocket_launch_rounded, iconColor: Colors.deepPurpleAccent,
        header: 'SPACE & ASTRONOMY',
        emoji: '🚀',
        title: '$agency: $mission ($date)',
        body: desc,
        category: 'Space & Astronomy Tech',
        subtitle: 'Agency: $agency • Date: $date',
        sourceName: source,
        url: url,
      );
    }
    
    if (widgetData.type.name == 'scienceFacts') {
      final sciData = widgetsContent?['science_facts'];
      final field = sciData?['field'] ?? 'Astrophysics';
      final rawFact = sciData?['fact'] as String?;
      final fact = (rawFact != null && rawFact.isNotEmpty && rawFact != 'Loading...')
          ? rawFact
          : 'The James Webb Space Telescope detected complex carbon-bearing molecules in an infant star system 1,000 light-years away.';
      final source = sciData?['source'] ?? 'ScienceDaily';
      final url = sciData?['url'];
      
      return _buildContainer(
        context: context,
        icon: Icons.biotech_rounded, iconColor: Colors.teal,
        header: 'SCIENCE DISCOVERIES',
        emoji: '🧬',
        title: field,
        body: fact,
        category: 'Scientific Discovery',
        subtitle: 'Field: $field',
        sourceName: source,
        url: url,
      );
    }
    
    if (widgetData.type.name == 'didYouKnow') {
      final triviaData = widgetsContent?['did_you_know'];
      final rawTrivia = triviaData?['trivia'] as String?;
      final trivia = (rawTrivia != null && rawTrivia.isNotEmpty && rawTrivia != 'Loading...')
          ? rawTrivia
          : 'Honey never spoils. Archaeologists have discovered 3,000-year-old honey in ancient Egyptian tombs that is still completely edible!';
      final source = triviaData?['source'] ?? 'Wikipedia';
      final url = triviaData?['url'];
      
      return _buildContainer(
        context: context,
        icon: Icons.help_center_rounded, iconColor: Colors.amber,
        header: 'DID YOU KNOW?',
        emoji: '🤯',
        title: 'Mind-bending Fact',
        body: trivia,
        category: 'Did You Know Trivia',
        subtitle: 'Curious Fact of the Day',
        sourceName: source,
        url: url,
      );
    }

    // Default Learn Today
    final learnData = widgetsContent?['learn_today'];
    final rawTitle = learnData?['title'] as String?;
    final title = (rawTitle != null && rawTitle.isNotEmpty) ? rawTitle : 'Did you know?';
    final rawFact = learnData?['fact'] as String?;
    final fact = (rawFact != null && rawFact.isNotEmpty && rawFact != '...')
        ? rawFact
        : 'Octopuses have three hearts, and two of them stop beating when they swim.';
    final source = learnData?['source'] ?? 'ScienceDaily';
    final url = learnData?['url'];
    
    return _buildContainer(
      context: context,
      icon: Icons.lightbulb_outline_rounded, iconColor: Colors.amber,
      header: source.toUpperCase(),
      emoji: '🪐',
      title: title,
      body: fact,
      category: 'Daily Knowledge',
      subtitle: 'Source: $source',
      sourceName: source,
      url: url,
    );
  }

  Widget _buildContainer({
    required BuildContext context,
    required IconData icon,
    required Color iconColor,
    required String header,
    required String emoji,
    required String title,
    required String body,
    required String category,
    required String subtitle,
    required String sourceName,
    String? url,
  }) {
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
                    Icon(icon, size: 18, color: iconColor),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        header,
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
          SizedBox(height: 10),
          InkWell(
            onTap: () {
              WidgetDetailModal.show(
                context: context,
                title: title,
                category: category,
                icon: icon,
                iconColor: iconColor,
                subtitle: subtitle,
                body: body,
                actionUrl: url,
                actionLabel: 'Open $sourceName',
              );
            },
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: context.colors.canvas,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('$emoji ', style: NezTextStyle.displayLarge(fontSize: 22)),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(title, style: NezTextStyle.displayLarge(fontSize: 14)),
                            SizedBox(height: 4),
                            Text(body, style: NezTextStyle.bodySmall(color: context.colors.muted, fontSize: 12.5)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: iconColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        'Source: $sourceName',
                        style: NezTextStyle.bodySmall(fontSize: 9.5, color: iconColor).copyWith(fontWeight: FontWeight.bold),
                      ),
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
