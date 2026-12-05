import 'package:flutter/material.dart';
import '../../../../core/theme/nez_colors.dart';
import '../../../../core/theme/nez_typography.dart';
import '../../../../shared/widgets/nez_shimmer.dart';
import '../../../feed/data/article_model.dart';
import '../../../feed/data/feed_provider.dart';
import 'package:intl/intl.dart';
import 'impact_models.dart';

// ── Overview Template Body ──────────────────────────────────────────────────────────

class OverviewTemplateBody extends StatelessWidget {
  const OverviewTemplateBody({
    required this.content,
    this.article,
    super.key,
  });

  final String content;
  final ApiArticle? article;

  @override
  Widget build(BuildContext context) {
    final bullets = article?.whyItMattersBullets ?? [];
    final headline = article?.title.trim() ?? '';
    final text = content.trim().isNotEmpty
        ? content.trim()
        : (article?.overview?.trim().isNotEmpty == true
            ? article!.overview!.trim()
            : '');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── What Happened Section ─────────────────────────────────────
        Row(
          children: [
            Icon(Icons.article_outlined, size: 18, color: context.colors.ink),
            SizedBox(width: 8),
            Text(
              'What Happened?',
              style: NezTextStyle.displayLarge(fontSize: 16, color: context.colors.ink),
            ),
          ],
        ),
        SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: context.colors.card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: context.colors.strokeLight, width: 1.5),
          ),
          child: Text(
            text.isNotEmpty
                ? text
                : (headline.isNotEmpty ? headline : 'Story overview is loading...'),
            style: NezTextStyle.body(fontSize: 14, color: context.colors.ink).copyWith(height: 1.6),
          ),
        ),
        if (bullets.isNotEmpty) ...[
          SizedBox(height: 18),
          Row(
            children: [
              Icon(Icons.bolt_rounded, size: 16, color: context.colors.ink),
              SizedBox(width: 6),
              Text(
                'Key Takeaways',
                style: NezTextStyle.displayLarge(fontSize: 14, color: context.colors.ink),
              ),
            ],
          ),
          SizedBox(height: 10),
          ...bullets.take(3).map((b) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      margin: EdgeInsets.only(top: 6),
                      width: 5,
                      height: 5,
                      decoration: BoxDecoration(
                        color: context.colors.ink,
                        shape: BoxShape.circle,
                      ),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        b,
                        style: NezTextStyle.body(fontSize: 13, color: context.colors.ink)
                            .copyWith(height: 1.4),
                      ),
                    ),
                  ],
                ),
              )),
        ],
        SizedBox(height: 16),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: context.colors.lavender.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: context.colors.lavender.withValues(alpha: 0.25)),
          ),
          child: Row(
            children: [
              Icon(Icons.auto_awesome, size: 15, color: context.colors.lavender),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Swipe left to reveal AI Analysis, Context & Impact',
                  style: NezTextStyle.chipLabel(fontSize: 11, color: context.colors.ink),
                ),
              ),
              Icon(Icons.arrow_forward_rounded, size: 14, color: context.colors.lavender),
            ],
          ),
        ),
      ],
    );
  }
}

// ── Instagram-Style Skeleton Body ──────────────────────────────────────────────────

class ImpactSkeletonBody extends StatelessWidget {
  const ImpactSkeletonBody({
    required this.panel,
    required this.accentColor,
    super.key,
  });

  final PanelData panel;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Pulsing AI status indicator
        _PulsingAIPill(accentColor: accentColor),
        SizedBox(height: 16),

        // Shimmer content matching the card template
        NezShimmer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (panel.type == PanelType.analysisTemplate)
                _buildAnalysisSkeleton(context)
              else if (panel.type == PanelType.contextTemplate)
                _buildContextSkeleton(context)
              else
                _buildImpactSkeleton(context),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAnalysisSkeleton(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        NezShimmerBlock(width: 170, height: 16, borderRadius: 6),
        SizedBox(height: 16),
        // Score bar placeholder
        Container(
          padding: EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              NezShimmerBlock(width: 18, height: 18, borderRadius: 4),
              SizedBox(width: 8),
              NezShimmerBlock(width: 100, height: 14, borderRadius: 4),
              SizedBox(width: 12),
              Expanded(child: NezShimmerBlock(width: double.infinity, height: 6, borderRadius: 3)),
              SizedBox(width: 12),
              NezShimmerBlock(width: 45, height: 14, borderRadius: 4),
            ],
          ),
        ),
        SizedBox(height: 16),
        // 4 metric rows
        for (int i = 0; i < 4; i++) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              children: [
                NezShimmerBlock(width: 16, height: 16, borderRadius: 4),
                SizedBox(width: 8),
                NezShimmerBlock(width: 110, height: 12, borderRadius: 4),
                Spacer(),
                NezShimmerBlock(width: 60, height: 12, borderRadius: 4),
              ],
            ),
          ),
        ],
        SizedBox(height: 12),
        // Verification footer block
        NezShimmerBlock(width: double.infinity, height: 50, borderRadius: 12),
      ],
    );
  }

  Widget _buildContextSkeleton(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        NezShimmerBlock(width: 160, height: 16, borderRadius: 6),
        SizedBox(height: 14),
        // 2 Box placeholders
        NezShimmerBlock(width: double.infinity, height: 74, borderRadius: 12),
        SizedBox(height: 10),
        NezShimmerBlock(width: double.infinity, height: 74, borderRadius: 12),
        SizedBox(height: 18),
        // Timeline placeholder
        Row(
          children: [
            NezShimmerBlock(width: 16, height: 16, borderRadius: 4),
            SizedBox(width: 8),
            NezShimmerBlock(width: 80, height: 14, borderRadius: 4),
          ],
        ),
        SizedBox(height: 10),
        for (int i = 0; i < 2; i++) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                NezShimmerBlock(width: 8, height: 8, borderRadius: 4),
                SizedBox(width: 12),
                NezShimmerBlock(width: 50, height: 12, borderRadius: 4),
                SizedBox(width: 10),
                Expanded(child: NezShimmerBlock(width: double.infinity, height: 12, borderRadius: 4)),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildImpactSkeleton(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        NezShimmerBlock(width: 170, height: 16, borderRadius: 6),
        SizedBox(height: 18),
        for (int i = 0; i < 4; i++) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                NezShimmerBlock(width: 20, height: 20, borderRadius: 6),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      NezShimmerBlock(width: 120, height: 14, borderRadius: 4),
                      SizedBox(height: 6),
                      NezShimmerBlock(width: double.infinity, height: 11, borderRadius: 4),
                      SizedBox(height: 4),
                      NezShimmerBlock(width: 160, height: 11, borderRadius: 4),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _PulsingAIPill extends StatefulWidget {
  const _PulsingAIPill({required this.accentColor});
  final Color accentColor;

  @override
  State<_PulsingAIPill> createState() => _PulsingAIPillState();
}

class _PulsingAIPillState extends State<_PulsingAIPill>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _animation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Opacity(
          opacity: _animation.value,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: widget.accentColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: widget.accentColor.withValues(alpha: 0.3),
                width: 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.auto_awesome_rounded,
                  size: 13,
                  color: widget.accentColor,
                ),
                SizedBox(width: 6),
                Text(
                  'AI Synthesizing Insights...',
                  style: NezTextStyle.chipLabel(
                    fontSize: 11,
                    color: context.colors.ink,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ── In-Card Error Body ─────────────────────────────────────────────────────────────

class ImpactErrorBody extends StatelessWidget {
  const ImpactErrorBody({
    this.onRetry,
    super.key,
  });

  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 36, horizontal: 16),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: context.colors.coral.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.sync_problem_rounded,
              color: context.colors.coral,
              size: 32,
            ),
          ),
          SizedBox(height: 16),
          Text(
            'Insights unavailable right now',
            style: NezTextStyle.displayLarge(fontSize: 15, color: context.colors.ink),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 6),
          Text(
            'We could not generate AI insights for this story.',
            style: NezTextStyle.body(fontSize: 12, color: context.colors.muted),
            textAlign: TextAlign.center,
          ),
          if (onRetry != null) ...[
            SizedBox(height: 18),
            GestureDetector(
              onTap: onRetry,
              behavior: HitTestBehavior.opaque,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  color: context.colors.coral,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.refresh_rounded, size: 16, color: Colors.white),
                    SizedBox(width: 6),
                    Text(
                      'Retry Analysis',
                      style: NezTextStyle.chipLabel(fontSize: 12, color: Colors.white),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}


// ── Context Template Body ──────────────────────────────────────────────────────────

class ContextTemplateBody extends StatelessWidget {
  const ContextTemplateBody({required this.data, super.key});
  final ContextData data;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Why did it happen?',
          style: NezTextStyle.displayLarge(fontSize: 16, color: context.colors.ink),
        ),
        SizedBox(height: 12),
        Column(
          children: [
            if (data.background.isNotEmpty)
              _buildBox(
                context,
                icon: Icons.article_outlined,
                title: 'Background',
                content: data.background,
              ),
            if (data.background.isNotEmpty && data.whyThisHappened.isNotEmpty)
              SizedBox(height: 8),
            if (data.whyThisHappened.isNotEmpty)
              _buildBox(
                context,
                icon: Icons.track_changes_outlined,
                title: 'Why This Happened',
                content: data.whyThisHappened,
              ),
          ],
        ),
        if (data.timeline.isNotEmpty) ...[
          SizedBox(height: 16),
          _buildSectionTitle(context, Icons.schedule_rounded, 'Timeline'),
          SizedBox(height: 8),
          _buildTimeline(context, data.timeline),
        ],
        if (data.keyEntities.isNotEmpty || data.relatedStories.isNotEmpty) ...[
          SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (data.keyEntities.isNotEmpty)
                Expanded(
                  child: _buildListSection(context, Icons.people_alt_outlined, 'Key Entities', data.keyEntities),
                ),
              if (data.keyEntities.isNotEmpty && data.relatedStories.isNotEmpty)
                SizedBox(width: 8),
              if (data.relatedStories.isNotEmpty)
                Expanded(
                  child: _buildListSection(context, Icons.link_rounded, 'Related Stories', data.relatedStories),
                ),
            ],
          ),
        ],
        if (data.importantTerms.isNotEmpty) ...[
          SizedBox(height: 16),
          _buildSectionTitle(context, Icons.menu_book_rounded, 'Important Terms'),
          SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: data.importantTerms.map((t) => _buildChip(context, t)).toList(),
          ),
        ],
      ],
    );
  }

  Widget _buildBox(BuildContext context, {required IconData icon, required String title, required String content}) {
    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: context.colors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: context.colors.strokeLight, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: context.colors.coral),
              SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  style: NezTextStyle.displayLarge(fontSize: 12, color: context.colors.ink),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          SizedBox(height: 8),
          Text(
            content,
            style: NezTextStyle.body(fontSize: 12, color: context.colors.ink).copyWith(height: 1.4),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, IconData icon, String title) {
    return Row(
      children: [
        Icon(icon, size: 16, color: context.colors.coral),
        SizedBox(width: 8),
        Text(
          title,
          style: NezTextStyle.displayLarge(fontSize: 14, color: context.colors.ink),
        ),
      ],
    );
  }

  Widget _buildTimeline(BuildContext context, List<TimelineEvent> events) {
    return Column(
      children: events.asMap().entries.map((entry) {
        final index = entry.key;
        final e = entry.value;
        final isLast = index == events.length - 1;
        
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Column(
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    margin: EdgeInsets.only(top: 4),
                    decoration: BoxDecoration(
                      color: context.colors.coral,
                      shape: BoxShape.circle,
                    ),
                  ),
                  if (!isLast)
                    Expanded(
                      child: Container(
                        width: 1.5,
                        color: context.colors.strokeLight,
                        margin: EdgeInsets.symmetric(vertical: 4),
                      ),
                    ),
                ],
              ),
              SizedBox(width: 12),
              SizedBox(
                width: 60,
                child: Text(
                  e.date,
                  style: NezTextStyle.displayLarge(fontSize: 11, color: context.colors.ink),
                ),
              ),
              SizedBox(width: 8),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(bottom: isLast ? 0 : 16),
                  child: Text(
                    e.event,
                    style: NezTextStyle.body(fontSize: 12).copyWith(height: 1.3),
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildListSection(BuildContext context, IconData icon, String title, List<String> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(context, icon, title),
        SizedBox(height: 8),
        ...items.map((i) => Padding(
          padding: EdgeInsets.only(bottom: 6),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.only(top: 6),
                child: Icon(Icons.circle, size: 4, color: context.colors.ink),
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  i,
                  style: NezTextStyle.body(fontSize: 12).copyWith(height: 1.3),
                ),
              ),
            ],
          ),
        )),
      ],
    );
  }

  Widget _buildChip(BuildContext context, String text) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: context.colors.coral.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: NezTextStyle.displayLarge(fontSize: 11, color: context.colors.coral),
      ),
    );
  }
}

// ── Impact Template Body ──────────────────────────────────────────────────────────

class ImpactTemplateBody extends StatelessWidget {
  const ImpactTemplateBody({required this.data, super.key});
  final ImpactData data;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Why does it matter?',
          style: NezTextStyle.displayLarge(fontSize: 16, color: context.colors.ink),
        ),
        SizedBox(height: 16),
        if (data.economic.isNotEmpty) _buildRow(context, Icons.monetization_on_outlined, 'Economic Impact', data.economic),
        if (data.whoIsAffected.isNotEmpty) _buildRow(context, Icons.groups_outlined, 'Who Is Affected', data.whoIsAffected),
        if (data.shortTerm.isNotEmpty) _buildRow(context, Icons.schedule_outlined, 'Short-term Impact', data.shortTerm),
        if (data.longTerm.isNotEmpty) _buildRow(context, Icons.trending_up_outlined, 'Long-term Impact', data.longTerm),
        if (data.whatCouldHappenNext.isNotEmpty) _buildRow(context, Icons.arrow_forward_outlined, 'What Could Happen Next?', data.whatCouldHappenNext),
      ],
    );
  }

  Widget _buildRow(BuildContext context, IconData icon, String title, String content) {
    return Padding(
      padding: EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: context.colors.yellow),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: NezTextStyle.displayLarge(fontSize: 14, color: context.colors.ink),
                ),
                SizedBox(height: 4),
                Text(
                  content,
                  style: NezTextStyle.body(fontSize: 13).copyWith(height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Analysis Template Body ──────────────────────────────────────────────────────────

class AnalysisTemplateBody extends StatelessWidget {
  const AnalysisTemplateBody({required this.data, super.key});
  final AnalysisData data;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'How reliable is this news?',
          style: NezTextStyle.displayLarge(fontSize: 16, color: context.colors.ink),
        ),
        SizedBox(height: 16),
        _buildScoreRow(context),
        SizedBox(height: 12),
        Divider(color: context.colors.strokeLight),
        SizedBox(height: 12),
        if (data.sourceReliability.isNotEmpty) _buildMetricRow(context, Icons.verified_outlined, 'Source Reliability', data.sourceReliability),
        if (data.crossSourceVerification.isNotEmpty) _buildMetricRow(context, Icons.people_alt_outlined, 'Cross-Source Verification', data.crossSourceVerification),
        if (data.biasLevel.isNotEmpty) _buildMetricRow(context, Icons.balance_outlined, 'Bias Level', data.biasLevel),
        if (data.emotionalLanguage.isNotEmpty) _buildMetricRow(context, Icons.sentiment_satisfied_outlined, 'Emotional Language', data.emotionalLanguage),
        if (data.propagandaIndicators.isNotEmpty) _buildMetricRow(context, Icons.warning_amber_outlined, 'Propaganda Indicators', data.propagandaIndicators),
        if (data.factConfidence.isNotEmpty) _buildMetricRow(context, Icons.check_circle_outline, 'Fact Confidence', data.factConfidence),
        if (data.missingInformation.isNotEmpty) _buildMetricRow(context, Icons.help_outline, 'Missing Information', data.missingInformation),
        SizedBox(height: 12),
        Container(
          padding: EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: context.colors.lavender.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: context.colors.lavender.withValues(alpha: 0.2)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.calendar_today_outlined, size: 16, color: context.colors.lavender),
              SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Last Verified', style: NezTextStyle.chipLabel(fontSize: 10, color: context.colors.muted)),
                    SizedBox(height: 2),
                    Text(DateFormat('h:mm a, MMM d, yyyy').format(DateTime.now()), style: NezTextStyle.body(fontSize: 11, color: context.colors.ink)),
                  ],
                ),
              ),
              Icon(Icons.layers_outlined, size: 16, color: context.colors.lavender),
              SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Sources Used', style: NezTextStyle.chipLabel(fontSize: 10, color: context.colors.muted)),
                    SizedBox(height: 2),
                    Text(data.sourcesUsed.join(', '), style: NezTextStyle.body(fontSize: 11, color: context.colors.ink)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildScoreRow(BuildContext context) {
    return Row(
      children: [
        Icon(Icons.shield_outlined, size: 18, color: context.colors.lavender),
        SizedBox(width: 8),
        Text('Credibility Score', style: NezTextStyle.displayLarge(fontSize: 13, color: context.colors.ink)),
        SizedBox(width: 12),
        Expanded(
          child: Stack(
            children: [
              Container(
                height: 6,
                decoration: BoxDecoration(
                  color: context.colors.strokeLight,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              FractionallySizedBox(
                widthFactor: (data.credibilityScore / 100.0).clamp(0.0, 1.0),
                child: Container(
                  height: 6,
                  decoration: BoxDecoration(
                    color: context.colors.lavender,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(width: 12),
        Text('${data.credibilityScore}/100', style: NezTextStyle.displayLarge(fontSize: 13, color: context.colors.ink)),
      ],
    );
  }

  Widget _buildMetricRow(BuildContext context, IconData icon, String title, String value) {
    Color valueColor = context.colors.ink;
    if (value.toLowerCase().contains('high')) valueColor = context.colors.coral;
    if (value.toLowerCase().contains('low')) valueColor = context.colors.lavender;
    if (title == 'Fact Confidence' && value.toLowerCase().contains('high')) valueColor = context.colors.lavender;

    return Padding(
      padding: EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 18, color: context.colors.lavender),
          SizedBox(width: 8),
          Expanded(
            flex: 2,
            child: Text(title, style: NezTextStyle.displayLarge(fontSize: 13, color: context.colors.ink)),
          ),
          SizedBox(width: 8),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: NezTextStyle.displayLarge(fontSize: 13, color: valueColor),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}
