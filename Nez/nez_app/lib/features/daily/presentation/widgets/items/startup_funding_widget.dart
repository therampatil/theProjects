import 'package:flutter/material.dart';
import '../../../../../core/theme/nez_colors.dart';
import '../../../../../core/theme/nez_typography.dart';
import '../../../data/daily_widget_models.dart';
import '../widget_detail_modal.dart';

class StartupFundingWidget extends StatelessWidget {
  final DashboardWidget widgetData;
  final Map<String, dynamic>? widgetsContent;
  final VoidCallback? onDelete;

  const StartupFundingWidget({
    super.key,
    required this.widgetData,
    this.widgetsContent,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    if (widgetData.type.name == 'founderStories') {
      final fData = widgetsContent?['founder_stories'] as Map<String, dynamic>?;
      final founder = fData?['founder'] ?? 'Bhavish Aggarwal';
      final company = fData?['company'] ?? 'Ola / Krutrim AI';
      final story = fData?['story'] ?? 'Building India\'s first AI unicorn from the ground up.';
      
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
                      Icon(Icons.person_pin_rounded, size: 18, color: context.colors.coral),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'FOUNDER STORIES',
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
                  title: '$founder ($company)',
                  category: 'Founder Story Brief',
                  icon: Icons.person_pin_rounded,
                  iconColor: context.colors.coral,
                  subtitle: 'Founder Journey & Lessons',
                  body: story,
                  actionUrl: 'https://yourstory.com',
                  actionLabel: 'Read Story on YourStory',
                );
              },
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(color: context.colors.canvas, borderRadius: BorderRadius.circular(12)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(founder, style: NezTextStyle.displayLarge(fontSize: 14)),
                    Text(company, style: NezTextStyle.bodySmall(color: context.colors.coral, fontSize: 11)),
                    SizedBox(height: 6),
                    Text(story, style: NezTextStyle.bodySmall(color: context.colors.muted, fontSize: 12.5), maxLines: 3, overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }
    
    if (widgetData.type.name == 'fundingRounds') {
      final vcData = widgetsContent?['vc_deals'] as Map<String, dynamic>?;
      final rawDeals = vcData?['deals'] as List<dynamic>?;
      final deals = (rawDeals != null && rawDeals.isNotEmpty)
          ? rawDeals.take(3).toList()
          : [
              {"company": "Zepto", "round": "Series F", "amount": "\$340M", "investor": "StepStone", "valuation": "\$5B"},
              {"company": "Krutrim AI", "round": "Series A", "amount": "\$50M", "investor": "Matrix Partners", "valuation": "\$1B"},
            ];
      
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
                      Icon(Icons.monetization_on_rounded, size: 18, color: Colors.green),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'VENTURE CAPITAL DEALS',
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
            if (deals.isEmpty) Text('Loading deals...', style: NezTextStyle.bodySmall(color: context.colors.muted, fontSize: 13))
            else Column(
              children: deals.map((d) {
                final deal = d as Map<String, dynamic>;
                return Padding(
                  padding: EdgeInsets.only(bottom: d == deals.last ? 0 : 8.0),
                  child: InkWell(
                    onTap: () {
                      WidgetDetailModal.show(
                        context: context,
                        title: '${deal['company']} ${deal['round']}',
                        category: 'Venture Capital Round',
                        icon: Icons.monetization_on_rounded,
                        iconColor: Colors.green,
                        subtitle: 'Amount: ${deal['amount']} • Investor: ${deal['investor']}',
                        body: '${deal['company']} secured ${deal['amount']} in ${deal['round']} funding round backed by ${deal['investor']}. Current valuation estimated at ${deal['valuation']}.',
                        keyValues: {
                          "Round": deal['round'] ?? '--',
                          "Amount": deal['amount'] ?? '--',
                          "Investor": deal['investor'] ?? '--',
                        },
                      );
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: EdgeInsets.all(10),
                      decoration: BoxDecoration(color: context.colors.canvas, borderRadius: BorderRadius.circular(12)),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('${deal['company']} (${deal['round']})', style: NezTextStyle.displayLarge(fontSize: 13), maxLines: 1, overflow: TextOverflow.ellipsis),
                                Text('Valuation: ${deal['valuation']}', style: NezTextStyle.bodySmall(fontSize: 11, color: context.colors.muted), maxLines: 1, overflow: TextOverflow.ellipsis),
                              ],
                            ),
                          ),
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(color: Colors.green.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(6)),
                            child: Text(deal['amount'] ?? '--', style: NezTextStyle.bodySmall(fontSize: 11, color: Colors.green).copyWith(fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      );
    }

    // Default Startups
    final startupsData = widgetsContent?['startups'] as Map<String, dynamic>?;
    final rawDeals = startupsData?['deals'] as List<dynamic>?;
    final deals = (rawDeals != null && rawDeals.isNotEmpty)
        ? rawDeals.take(3).toList()
        : [
            {"company": "Zepto", "round": "Series F", "amount": "\$340M", "investor": "StepStone", "valuation": "\$5B"},
            {"company": "Krutrim AI", "round": "Series A", "amount": "\$50M", "investor": "Matrix Partners", "valuation": "\$1B"},
          ];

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
                    Icon(Icons.rocket_launch_rounded, size: 18, color: context.colors.coral),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'STARTUPS & FUNDING DEALS',
                        style: NezTextStyle.eyebrow(color: context.colors.ink, fontSize: 10).copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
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
          SizedBox(height: 10),
          if (deals.isEmpty)
            Text('Loading startup deals...', style: NezTextStyle.bodySmall(color: context.colors.muted, fontSize: 13))
          else
            Column(
              children: deals.map((d) {
                final deal = d as Map<String, dynamic>;
                return Padding(
                  padding: EdgeInsets.only(bottom: d == deals.last ? 0 : 8.0),
                  child: _StartupDealCard(
                    company: deal['company'] ?? '--',
                    round: deal['round'] ?? '--',
                    amount: deal['amount'] ?? '--',
                    investor: deal['investor'] ?? '--',
                  ),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }
}

class _StartupDealCard extends StatelessWidget {
  final String company;
  final String round;
  final String amount;
  final String investor;

  const _StartupDealCard({
    required this.company,
    required this.round,
    required this.amount,
    required this.investor,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        WidgetDetailModal.show(
          context: context,
          title: '$company ($round)',
          category: 'Startup Investment Deal',
          icon: Icons.rocket_launch_rounded,
          iconColor: context.colors.coral,
          subtitle: 'Amount Raised: $amount',
          body: '$company announced raising $amount in $round funding led by $investor.',
          keyValues: {
            "Round": round,
            "Amount": amount,
            "Lead Investor": investor,
          },
          actionUrl: 'https://inc42.com',
          actionLabel: 'Read on Inc42',
        );
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: context.colors.canvas,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('$company ($round)', style: NezTextStyle.displayLarge(fontSize: 13.5)),
                  SizedBox(height: 2),
                  Text('Lead: $investor', style: NezTextStyle.bodySmall(fontSize: 10.5, color: context.colors.muted)),
                ],
              ),
            ),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: context.colors.coral.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                amount,
                style: NezTextStyle.bodySmall(fontSize: 11, color: context.colors.coral).copyWith(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
