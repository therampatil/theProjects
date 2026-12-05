import 'dart:async';
import 'package:flutter/material.dart';
import '../../../../core/theme/nez_colors.dart';
import '../../../../core/theme/nez_typography.dart';
import '../../../feed/data/article_model.dart';
import '../../../feed/data/feed_provider.dart';
import 'impact_models.dart';
import 'template_bodies.dart';

// ── Impact Card Pager ──────────────────────────────────────────────────────────

class ImpactCardPager extends StatefulWidget {
  const ImpactCardPager({
    required this.impact,
    required this.pageController,
    required this.currentPage,
    required this.onPageChanged,
    this.article,
    this.isLoading = false,
    this.hasError = false,
    this.onRetry,
    super.key,
  });

  final ArticleImpact impact;
  final PageController pageController;
  final int currentPage;
  final ValueChanged<int> onPageChanged;
  final ApiArticle? article;
  final bool isLoading;
  final bool hasError;
  final VoidCallback? onRetry;

  @override
  State<ImpactCardPager> createState() => _ImpactCardPagerState();
}

class _ImpactCardPagerState extends State<ImpactCardPager> {
  int _revealedCount = 4;
  Timer? _revealTimer;

  @override
  void initState() {
    super.initState();
    if (widget.isLoading) {
      _revealedCount = 0;
    }
  }

  @override
  void didUpdateWidget(ImpactCardPager oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isLoading && !widget.isLoading && !widget.hasError) {
      // Transitioned from loading to loaded!
      _startStaggeredReveal();
    } else if (widget.hasError) {
      _revealedCount = 4;
      _revealTimer?.cancel();
    }
  }

  void _startStaggeredReveal() {
    _revealedCount = 1; // Reveal Overview first immediately
    int step = 1;
    _revealTimer?.cancel();

    // Move to first card if not there already
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (widget.currentPage != 0 && widget.pageController.hasClients) {
        widget.pageController.jumpToPage(0);
      }
    });

    _revealTimer = Timer.periodic(const Duration(milliseconds: 1400), (timer) {
      step++;
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        _revealedCount = step;
      });
      if (step <= 4) {
        // Automatically swipe to the newly revealed card to hit that dopamine!
        if (widget.pageController.hasClients) {
          widget.pageController.animateToPage(
            step - 1,
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeOutCubic,
          );
        }
      } else {
        timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _revealTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var panels = buildImpactPanels(
      widget.impact,
      article: widget.article,
      isLoading: widget.isLoading,
      hasError: widget.hasError,
      onRetry: widget.onRetry,
    );

    // Override the loading state for staggered effect
    if (!widget.isLoading && !widget.hasError && _revealedCount < panels.length) {
      panels = [
        for (int i = 0; i < panels.length; i++)
          panels[i].copyWith(isLoading: i >= _revealedCount)
      ];
    }

    return PageView.builder(
      controller: widget.pageController,
      onPageChanged: widget.onPageChanged,
      physics: const BouncingScrollPhysics(),
      itemCount: panels.length,
      itemBuilder: (context, index) {
        final panel = panels[index];
        final isActive = index == widget.currentPage;
        return AnimatedScale(
          scale: isActive ? 1 : 0.95,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
          child: Align(
            alignment: Alignment.topCenter,
            child: ImpactCard(panel: panel, index: index, total: panels.length),
          ),
        );
      },
    );
  }
}

// ── Impact Card ────────────────────────────────────────────────────────────────

class ImpactCard extends StatelessWidget {
  const ImpactCard({
    required this.panel,
    required this.index,
    required this.total,
    super.key,
  });

  final PanelData panel;
  final int index;
  final int total;

  Color _accentColor(BuildContext context) {
    switch (index) {
      case 0:
        return context.colors.ink;      // Overview — charcoal / ink header
      case 1:
        return context.colors.lavender; // Analysis — lavender header
      case 2:
        return context.colors.coral;    // Context — coral header
      default:
        return context.colors.yellow;   // Impact — yellow header
    }
  }

  Color _accentTextColor(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    switch (index) {
      case 0:
        return isDark ? const Color(0xFF1A1A2E) : Colors.white;
      case 1:
        return isDark ? const Color(0xFF1A1A2E) : Colors.white;
      case 2:
        return isDark ? const Color(0xFF1A1A2E) : Colors.white;
      default:
        return const Color(0xFF1A1A2E);
    }
  }

  @override
  Widget build(BuildContext context) {
    final accent = _accentColor(context);
    final accentText = _accentTextColor(context);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 8),
      child: Container(
        decoration: BoxDecoration(
          color: context.colors.card,
          border: Border.all(color: context.colors.strokeLight, width: 1.5),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: context.colors.ink.withValues(alpha: 0.08),
              blurRadius: 0,
              offset: Offset(5, 5),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Coloured header band ─────────────────────────────────────
            Container(
              width: double.infinity,
              padding: EdgeInsets.fromLTRB(20, 16, 20, 16),
              decoration: BoxDecoration(
                color: accent,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(22),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      panel.label,
                      style: NezTextStyle.chipLabel(
                        fontSize: 12,
                        color: accentText,
                      ),
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: accentText.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(40),
                      border: Border.all(
                        color: accentText.withValues(alpha: 0.3),
                        width: 1,
                      ),
                    ),
                    child: Text(
                      '${panel.labelIndex} / 0$total',
                      style: NezTextStyle.chipLabel(
                        fontSize: 10,
                        color: accentText,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ── Card body ────────────────────────────────────────────────
            Flexible(
              child: SingleChildScrollView(
                physics: BouncingScrollPhysics(),
                padding: EdgeInsets.fromLTRB(20, 18, 20, 18),
                child: panel.isLoading
                    ? ImpactSkeletonBody(panel: panel, accentColor: accent)
                    : (panel.hasError
                        ? ImpactErrorBody(onRetry: panel.onRetry)
                        : _buildBody(panel)),
              ),
            ),

            // ── Swipe hint ───────────────────────────────────────────────
            if (index < total - 1)
              Padding(
                padding: EdgeInsets.fromLTRB(20, 0, 20, 14),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      'swipe',
                      style: NezTextStyle.subtitle(fontSize: 11).copyWith(color: context.colors.ink),
                    ),
                    SizedBox(width: 2),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 16,
                      color: context.colors.ink,
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(PanelData panel) {
    switch (panel.type) {
      case PanelType.overviewTemplate:
        return OverviewTemplateBody(
          content: panel.content,
          article: panel.article,
        );
      case PanelType.contextTemplate:
        return panel.contextData != null
            ? ContextTemplateBody(data: panel.contextData!)
            : ImpactErrorBody(onRetry: panel.onRetry);
      case PanelType.impactTemplate:
        return panel.impactData != null
            ? ImpactTemplateBody(data: panel.impactData!)
            : ImpactErrorBody(onRetry: panel.onRetry);
      case PanelType.analysisTemplate:
        return panel.analysisData != null
            ? AnalysisTemplateBody(data: panel.analysisData!)
            : ImpactErrorBody(onRetry: panel.onRetry);
      case PanelType.bullets:
        return BulletsBody(bullets: panel.bullets ?? []);
      case PanelType.paragraph:
        return ParagraphBody(text: panel.content);
    }
  }
}

// ── Paragraph body ─────────────────────────────────────────────────────────────

class ParagraphBody extends StatelessWidget {
  const ParagraphBody({required this.text, super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final paragraphs = text.split('\n');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (int i = 0; i < paragraphs.length; i++) ...[
          if (paragraphs[i].trim().isNotEmpty)
            Text(
              paragraphs[i].trim(),
              style: NezTextStyle.body(fontSize: 15).copyWith(height: 1.65),
              softWrap: true,
            ),
          if (i < paragraphs.length - 1) SizedBox(height: 12),
        ],
      ],
    );
  }
}

// ── Bullets body ───────────────────────────────────────────────────────────────

class BulletsBody extends StatelessWidget {
  const BulletsBody({required this.bullets, super.key});

  final List<String> bullets;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: bullets.asMap().entries.map((entry) {
        return Padding(
          padding: EdgeInsets.only(bottom: 16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Numbered badge
              Container(
                margin: EdgeInsets.only(top: 2),
                width: 22,
                height: 22,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: context.colors.yellow.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(7),
                  border: Border.all(
                    color: context.colors.yellow.withValues(alpha: 0.5),
                    width: 1.5,
                  ),
                ),
                child: Text(
                  '${entry.key + 1}',
                  style: NezTextStyle.chipLabel(
                    fontSize: 10,
                    color: context.colors.ink,
                  ),
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  entry.value,
                  style: NezTextStyle.body(fontSize: 15).copyWith(height: 1.55),
                  softWrap: true,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

// ── Page indicator ─────────────────────────────────────────────────────────────

class ImpactPageIndicator extends StatelessWidget {
  const ImpactPageIndicator({
    required this.count,
    required this.current,
    super.key,
  });

  final int count;
  final int current;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (i) {
        final isActive = i == current;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          margin: EdgeInsets.symmetric(horizontal: 4),
          width: isActive ? 28 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: isActive
                ? context.colors.ink
                : context.colors.muted.withValues(alpha: 0.25),
            borderRadius: BorderRadius.circular(4),
          ),
        );
      }),
    );
  }
}
