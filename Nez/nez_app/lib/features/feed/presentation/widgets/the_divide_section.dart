import 'package:flutter/material.dart';
import '../../../../core/theme/nez_colors.dart';
import '../../../../core/theme/nez_typography.dart';

import '../../data/feed_provider.dart';

class TheDivideSection extends StatefulWidget {
  const TheDivideSection({
    required this.divideData,
    required this.userVote,
    required this.onVote,
    super.key,
  });

  final DailyDivideData divideData;
  final String? userVote;
  final ValueChanged<String> onVote;

  @override
  State<TheDivideSection> createState() => _TheDivideSectionState();
}

class _TheDivideSectionState extends State<TheDivideSection> {
  String? _pendingVoteChange;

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

  void _handleVote(String side) {
    if (widget.userVote == null) {
      widget.onVote(side);
    } else if (widget.userVote != side) {
      setState(() => _pendingVoteChange = side);
    }
  }

  void _confirmVoteChange() {
    if (_pendingVoteChange != null) {
      widget.onVote(_pendingVoteChange!);
      setState(() => _pendingVoteChange = null);
    }
  }

  void _cancelVoteChange() => setState(() => _pendingVoteChange = null);

  @override
  Widget build(BuildContext context) {
    int forVotes = widget.divideData.voteForCount;
    int againstVotes = widget.divideData.voteAgainstCount;
    if (widget.userVote == 'for') forVotes++;
    if (widget.userVote == 'against') againstVotes++;

    final totalVotes = forVotes + againstVotes;
    final forPercentage =
        totalVotes > 0 ? (forVotes / totalVotes * 100).round() : 50;
    final againstPercentage = 100 - forPercentage;

    return Stack(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Section header ───────────────────────────────────────────
            _NezSectionHeader(
              title: 'The Divide',
              subtitle: 'See where opinions split and make your choice count.',
            ),
            SizedBox(height: 22),

            // ── Main card ─────────────────────────────────────────────────
            Container(
              decoration: BoxDecoration(
                color: context.colors.card,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: context.colors.strokeLight, width: 1.5),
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Top band ─────────────────────────────────────────────
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.fromLTRB(22, 22, 22, 20),
                    decoration: BoxDecoration(
                      color: context.colors.ink,
                      borderRadius: BorderRadius.vertical(
                          top: Radius.circular(26)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Tags + vote status row
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children:
                                    widget.divideData.tags.map((tag) {
                                  return Container(
                                    width: 32,
                                    height: 32,
                                    decoration: BoxDecoration(
                                      color: context.colors.yellow,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      _getCategoryIcon(tag),
                                      size: 16,
                                      color: Colors.black87,
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                            SizedBox(width: 12),
                            // Vote status pill
                            Container(
                              padding: EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(
                                color: widget.userVote == null
                                    ? Colors.white.withValues(alpha: 0.08)
                                    : context.colors.coral
                                        .withValues(alpha: 0.22),
                                borderRadius: BorderRadius.circular(40),
                                border: Border.all(
                                  color: widget.userVote == null
                                      ? Colors.white.withValues(alpha: 0.2)
                                      : context.colors.coral
                                          .withValues(alpha: 0.6),
                                  width: 1.5,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    widget.userVote == null
                                        ? Icons.touch_app_rounded
                                        : Icons.check_circle_rounded,
                                    size: 14,
                                    color: widget.userVote == null
                                        ? Colors.white
                                        : context.colors.coral,
                                  ),
                                  SizedBox(width: 6),
                                  Text(
                                    widget.userVote == null
                                        ? 'Tap to vote'
                                        : 'Voted',
                                    style: NezTextStyle.chipLabel(
                                      fontSize: 10,
                                      color: widget.userVote == null
                                          ? Colors.white
                                          : context.colors.coral,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 16),
                        // Title
                        Text(
                          widget.divideData.title,
                          style: NezTextStyle.displayLarge(fontSize: 26)
                              .copyWith(
                                color: context.colors.canvas,
                                height: 1.15,
                              ),
                        ),
                        SizedBox(height: 10),
                        // Description
                        Text(
                          widget.divideData.description,
                          style: NezTextStyle.subtitle(fontSize: 14)
                              .copyWith(
                                color: context.colors.canvas.withValues(alpha: 0.8),
                                height: 1.5,
                              ),
                        ),
                      ],
                    ),
                  ),

                  // ── Body section ─────────────────────────────────────────
                  Padding(
                    padding: EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Live pulse card
                        Container(
                          padding: EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: context.colors.canvas,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                                color: context.colors.strokeLight, width: 1.5),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    'LIVE PULSE',
                                    style: NezTextStyle.eyebrow(
                                        color: context.colors.muted,
                                        fontSize: 10),
                                  ),
                                  Spacer(),
                                  Text(
                                    '${_formatVotes(totalVotes)} votes',
                                    style: NezTextStyle.bodySmall(
                                        fontSize: 12),
                                  ),
                                ],
                              ),
                              SizedBox(height: 14),
                              Row(
                                children: [
                                  Expanded(
                                    child: _VoteLegend(
                                      label: 'For',
                                      count: forVotes,
                                      color: context.colors.ink,
                                    ),
                                  ),
                                  SizedBox(width: 16),
                                  Expanded(
                                    child: _VoteLegend(
                                      label: 'Against',
                                      count: againstVotes,
                                      color: context.colors.coral,
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 12),
                              // Progress bar
                              ClipRRect(
                                borderRadius: BorderRadius.circular(999),
                                child: SizedBox(
                                  height: 10,
                                  child: Row(
                                    children: [
                                      Expanded(
                                        flex: forPercentage,
                                        child: Container(
                                            color: context.colors.ink),
                                      ),
                                      Expanded(
                                        flex: againstPercentage,
                                        child: Container(
                                            color: context.colors.coral),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        SizedBox(height: 16),

                        // Vote sides
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final stacked = constraints.maxWidth < 520;
                            if (stacked) {
                              return Column(
                                children: [
                                  _VoteSide(
                                    label: 'FOR IT',
                                    description:
                                        widget.divideData.argumentFor,
                                    percentage: widget.userVote != null
                                        ? forPercentage
                                        : null,
                                    isSelected: widget.userVote == 'for',
                                    accentColor: context.colors.ink,
                                    onTap: () => _handleVote('for'),
                                  ),
                                  SizedBox(height: 12),
                                  _VoteSide(
                                    label: 'AGAINST',
                                    description:
                                        widget.divideData.argumentAgainst,
                                    percentage: widget.userVote != null
                                        ? againstPercentage
                                        : null,
                                    isSelected: widget.userVote == 'against',
                                    accentColor: context.colors.coral,
                                    onTap: () => _handleVote('against'),
                                  ),
                                ],
                              );
                            }
                            return Row(
                              children: [
                                Expanded(
                                  child: _VoteSide(
                                    label: 'FOR IT',
                                    description:
                                        widget.divideData.argumentFor,
                                    percentage: widget.userVote != null
                                        ? forPercentage
                                        : null,
                                    isSelected: widget.userVote == 'for',
                                    accentColor: context.colors.ink,
                                    onTap: () => _handleVote('for'),
                                  ),
                                ),
                                SizedBox(width: 12),
                                Expanded(
                                  child: _VoteSide(
                                    label: 'AGAINST',
                                    description:
                                        widget.divideData.argumentAgainst,
                                    percentage: widget.userVote != null
                                        ? againstPercentage
                                        : null,
                                    isSelected: widget.userVote == 'against',
                                    accentColor: context.colors.coral,
                                    onTap: () => _handleVote('against'),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),

                        SizedBox(height: 16),
                        Text(
                          widget.userVote == null
                              ? 'Pick a side to see where the crowd is leaning.'
                              : 'Your vote is in. Keep watching how the split shifts.',
                          style: NezTextStyle.subtitle(fontSize: 12)
                              .copyWith(height: 1.45),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),

        // ── Vote change confirmation overlay ─────────────────────────────────
        if (_pendingVoteChange != null)
          Positioned.fill(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _NezSectionHeader(
                  title: 'The Divide',
                  subtitle:
                      'See where opinions split and make your choice count.',
                ),
                SizedBox(height: 22),
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: context.colors.ink.withValues(alpha: 0.88),
                      borderRadius: BorderRadius.circular(28),
                    ),
                    child: Center(
                      child: Container(
                        margin: EdgeInsets.all(24),
                        padding: EdgeInsets.all(28),
                        decoration: BoxDecoration(
                          color: context.colors.canvas,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                              color: context.colors.strokeLight, width: 1.5),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 60,
                              height: 60,
                              decoration: BoxDecoration(
                                color: context.colors.card,
                                shape: BoxShape.circle,
                                border: Border.all(
                                    color: context.colors.strokeLight, width: 1.5),
                              ),
                              child: Icon(Icons.swap_horiz_rounded,
                                  size: 28, color: context.colors.coral),
                            ),
                            SizedBox(height: 16),
                            Text(
                              'Change your opinion?',
                              style: NezTextStyle.displayLarge(fontSize: 22),
                            ),
                            SizedBox(height: 10),
                            Text(
                              "You're switching from ${widget.userVote == 'for' ? 'FOR IT' : 'AGAINST'} to ${_pendingVoteChange == 'for' ? 'FOR IT' : 'AGAINST'}.",
                              textAlign: TextAlign.center,
                              style:
                                  NezTextStyle.subtitle(fontSize: 14)
                                      .copyWith(height: 1.5),
                            ),
                            SizedBox(height: 24),
                            Row(
                              children: [
                                Expanded(
                                  child: GestureDetector(
                                    onTap: _cancelVoteChange,
                                    child: Container(
                                      padding: EdgeInsets.symmetric(
                                          vertical: 14),
                                      decoration: BoxDecoration(
                                        color: context.colors.card,
                                        borderRadius:
                                            BorderRadius.circular(40),
                                        border: Border.all(
                                            color: context.colors.strokeLight,
                                            width: 1.5),
                                      ),
                                      child: Text(
                                        'Cancel',
                                        textAlign: TextAlign.center,
                                        style: NezTextStyle.button(
                                          color: context.colors.ink,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(width: 12),
                                Expanded(
                                  child: GestureDetector(
                                    onTap: _confirmVoteChange,
                                    child: Container(
                                      padding: EdgeInsets.symmetric(
                                          vertical: 14),
                                      decoration: BoxDecoration(
                                        color: context.colors.coral,
                                        borderRadius:
                                            BorderRadius.circular(40),
                                        border: Border.all(
                                            color: context.colors.strokeInk,
                                            width: 1.5),
                                        boxShadow: [
                                          BoxShadow(
                                            color: context.colors.coralGlow,
                                            blurRadius: 10,
                                            offset: Offset(0, 4),
                                          ),
                                        ],
                                      ),
                                      child: Text(
                                        'Confirm',
                                        textAlign: TextAlign.center,
                                        style: NezTextStyle.button(),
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
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

// ── Nez Section Header ────────────────────────────────────────────────────────

String _formatVotes(int count) {
  if (count < 1000) return count.toString();
  if (count < 1000000) {
    String formatted = (count / 1000).toStringAsFixed(1);
    if (formatted.endsWith('.0')) formatted = formatted.substring(0, formatted.length - 2);
    return '${formatted}k';
  }
  String formatted = (count / 1000000).toStringAsFixed(1);
  if (formatted.endsWith('.0')) formatted = formatted.substring(0, formatted.length - 2);
  return '${formatted}M';
}

class _NezSectionHeader extends StatelessWidget {
  const _NezSectionHeader({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'TODAY\'S FEATURE',
          style:
              NezTextStyle.eyebrow(color: context.colors.muted, fontSize: 10),
        ),
        SizedBox(height: 4),
        Text(title, style: NezTextStyle.displayLarge(fontSize: 32)),
        SizedBox(height: 6),
        Text(subtitle, style: NezTextStyle.subtitle(fontSize: 14)),
      ],
    );
  }
}

// ── Vote Legend ────────────────────────────────────────────────────────────────

class _VoteLegend extends StatelessWidget {
  const _VoteLegend({
    required this.label,
    required this.count,
    required this.color,
  });
  final String label;
  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        SizedBox(width: 8),
        Flexible(
          child: Text(
            '$label: ${_formatVotes(count)}',
            style: NezTextStyle.bodySmall(fontSize: 13),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

// ── Vote Side ──────────────────────────────────────────────────────────────────

class _VoteSide extends StatelessWidget {
  const _VoteSide({
    required this.label,
    required this.description,
    required this.percentage,
    required this.isSelected,
    required this.accentColor,
    required this.onTap,
  });

  final String label;
  final String description;
  final int? percentage;
  final bool isSelected;
  final Color accentColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: isSelected
              ? accentColor.withValues(alpha: 0.08)
              : context.colors.canvas,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? accentColor : context.colors.strokeLight,
            width: isSelected ? 2.0 : 1.5,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  label,
                  style: NezTextStyle.chipLabel(
                    fontSize: 11,
                    color: accentColor,
                  ),
                ),
                Spacer(),
                if (percentage != null)
                  Text(
                    '$percentage%',
                    style: NezTextStyle.displayLarge(
                      fontSize: 22,
                      color: accentColor,
                    ),
                  ),
              ],
            ),
            SizedBox(height: 10),
            Text(
              description,
              style:
                  NezTextStyle.body(fontSize: 14).copyWith(height: 1.45),
            ),
            if (percentage != null) ...[
              SizedBox(height: 14),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: percentage! / 100,
                  minHeight: 6,
                  backgroundColor: context.colors.strokeLight,
                  valueColor: AlwaysStoppedAnimation(accentColor),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
