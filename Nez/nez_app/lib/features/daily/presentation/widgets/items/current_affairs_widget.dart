import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../../core/theme/nez_colors.dart';
import '../../../../../core/theme/nez_typography.dart';
import '../../../data/daily_widget_models.dart';
import '../widget_detail_modal.dart';

class CurrentAffairsWidget extends StatelessWidget {
  final DashboardWidget widgetData;
  final Map<String, dynamic>? widgetsContent;
  final VoidCallback? onDelete;

  const CurrentAffairsWidget({
    super.key,
    required this.widgetData,
    this.widgetsContent,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isGovtExams = widgetData.type.name == 'govtExams';
    final isCurrentAffairs = widgetData.type.name == 'currentAffairs';
    
    if (isGovtExams) {
      final rawExams = widgetsContent?['govt_exams']?['exams'] as List<dynamic>?;
      final exams = (rawExams != null && rawExams.isNotEmpty)
          ? rawExams
          : [
              {"title": "UPSC CSE Prelims 2026", "status": "Notification Active", "date": "24 May 2026"},
              {"title": "SSC CGL Tier-1", "status": "Admit Card Available", "date": "18 Sep 2026"},
              {"title": "IBPS PO Prelims", "status": "Application Live", "date": "12 Oct 2026"},
            ];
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
                      Icon(Icons.apartment_rounded, size: 18, color: context.colors.lavenderDark),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'UPCOMING GOVT EXAMS',
                          style: NezTextStyle.eyebrow(color: context.colors.lavenderDark, fontSize: 10).copyWith(fontWeight: FontWeight.bold),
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
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: context.colors.canvas, borderRadius: BorderRadius.circular(12)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: exams.map((e) {
                  return InkWell(
                    onTap: () {
                      WidgetDetailModal.show(
                        context: context,
                        title: e['title'] ?? 'Govt Exam',
                        category: 'Government Exam Alert',
                        icon: Icons.apartment_rounded,
                        iconColor: context.colors.lavenderDark,
                        subtitle: 'Status: ${e['status'] ?? ''}',
                        body: 'Official exam update for ${e['title']}. Make sure your admit card and documents are prepared before ${e['date'] ?? 'the exam date'}.',
                        keyValues: {
                          "Status": e['status'] ?? '--',
                          "Date": e['date'] ?? '--',
                        },
                        actionUrl: e['url'],
                        actionLabel: 'View Official Notification',
                      );

                    },
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 10, top: 4),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(e['title'] ?? '', style: NezTextStyle.body(color: context.colors.ink, fontSize: 13.5)),
                                const SizedBox(height: 2),
                                Text(e['status'] ?? '', style: NezTextStyle.bodySmall(color: context.colors.coral, fontSize: 11)),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: context.colors.lavender.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(e['date'] ?? '', style: NezTextStyle.eyebrow(color: context.colors.lavenderDark, fontSize: 9).copyWith(fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      );
    }
    
    if (isCurrentAffairs) {
      final rawAffairs = widgetsContent?['current_affairs']?['articles'] as List<dynamic>?;
      final affairsList = (rawAffairs != null && rawAffairs.isNotEmpty)
          ? rawAffairs
          : [
              {"headline": "India advances renewable green energy corridor infrastructure phase II", "source": "The Hindu"},
              {"headline": "RBI holds repo rate steady at 6.5%; projects GDP growth at 7.2%", "source": "Economic Times"},
            ];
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
                      Icon(Icons.menu_book_rounded, size: 18, color: context.colors.lavenderDark),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'CURRENT AFFAIRS',
                          style: NezTextStyle.eyebrow(color: context.colors.lavenderDark, fontSize: 10).copyWith(fontWeight: FontWeight.bold),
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
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: context.colors.canvas, borderRadius: BorderRadius.circular(12)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: affairsList.map((a) {
                  return InkWell(
                    onTap: () {
                      WidgetDetailModal.show(
                        context: context,
                        title: a['headline'] ?? 'Current Affairs Headline',
                        category: 'Current Affairs',
                        icon: Icons.menu_book_rounded,
                        iconColor: context.colors.lavenderDark,
                        subtitle: 'Source: ${a['source'] ?? 'Global News'}',
                        body: '${a['headline']}. Stay updated on national and international policy, economics, and developments.',
                        actionUrl: a['url'],
                        actionLabel: 'Read Article',
                      );
                    },
                    borderRadius: BorderRadius.circular(6),
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 8, top: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('• ', style: NezTextStyle.bodySmall(color: context.colors.coral).copyWith(fontWeight: FontWeight.bold)),
                          Expanded(
                            child: Text(
                              '${a['headline']} (${a['source']})',
                              style: NezTextStyle.bodySmall(color: context.colors.ink, fontSize: 12.5),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      );
    }

    if (widgetData.type == WidgetType.upsc) {
      final rawUpsc = widgetsContent?['upsc_daily'] as Map<String, dynamic>?;
      final title = rawUpsc?['title'] ?? 'Electoral Reforms & Transparency in Campaign Financing';
      final paper = rawUpsc?['paper'] ?? 'GS Paper II: Polity & Governance';
      final rawPoints = rawUpsc?['key_points'] as List<dynamic>?;
      final keyPoints = (rawPoints != null && rawPoints.isNotEmpty)
          ? rawPoints.map((p) => p.toString()).toList()
          : [
              'Supreme Court struck down Electoral Bonds Scheme as unconstitutional, violating Article 19(1)(a) (Right to Information).',
              'Section 29C of RPA 1951 and Companies Act Section 182 amendments were nullified.',
              'Applied Proportionality Test: voter fundamental right to know outweighs donor privacy in democracy.',
            ];
      final prelimsPointer = rawUpsc?['prelims_pointer'] ??
          'Articles 19(1)(a), 324 (ECI plenary powers); Section 29C of RPA 1951.';
      final mainsAngle = rawUpsc?['mains_angle'] ??
          'Examine the balance between curbing unaccounted cash in politics and ensuring donor transparency.';
      final source = rawUpsc?['source'] ?? 'PIB & Supreme Court of India';
      final url = rawUpsc?['url'] as String?;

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
                      Icon(Icons.school_rounded, size: 18, color: context.colors.lavenderDark),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'UPSC CIVIL SERVICES DAILY',
                          style: NezTextStyle.eyebrow(color: context.colors.lavenderDark, fontSize: 10).copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: Icon(Icons.share_rounded, size: 16, color: context.colors.muted),
                      onPressed: () {
                        Share.share('$paper: $title\n\nKey Points:\n${keyPoints.map((p) => "• $p").join("\n")}\n\n🎯 Prelims Focus: $prelimsPointer\n\nVia Nez Daily App');
                      },
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                    const SizedBox(width: 10),
                    if (onDelete != null)
                      GestureDetector(
                        onTap: onDelete,
                        child: Icon(Icons.close_rounded, size: 16, color: context.colors.muted),
                      ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),
            InkWell(
              onTap: () {
                WidgetDetailModal.show(
                  context: context,
                  title: title,
                  category: paper,
                  icon: Icons.school_rounded,
                  iconColor: context.colors.lavenderDark,
                  subtitle: 'Source: $source',
                  body: '$title\n\nSyllabus Relevance: $paper\n\nCore IAS Takeaways:\n${keyPoints.map((p) => "• $p").join("\n\n")}\n\n🎯 Prelims Focus:\n$prelimsPointer\n\n✍️ Mains Analytical Dimension:\n$mainsAngle',
                  keyValues: {
                    'Paper': paper,
                    'Prelims Focus': prelimsPointer,
                    'Source': source,
                  },
                  actionUrl: url,
                  actionLabel: 'Read Official PIB / Source',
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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
                          decoration: BoxDecoration(
                            color: context.colors.lavenderDark.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            paper.toUpperCase(),
                            style: NezTextStyle.eyebrow(color: context.colors.lavenderDark, fontSize: 9).copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Text(
                          'High Yield',
                          style: NezTextStyle.eyebrow(color: context.colors.coral, fontSize: 9).copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      title,
                      style: NezTextStyle.body(fontSize: 13.5, color: context.colors.ink).copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...keyPoints.take(2).map((pt) => Padding(
                          padding: const EdgeInsets.only(bottom: 5),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('• ', style: NezTextStyle.bodySmall(color: context.colors.lavenderDark, fontSize: 12).copyWith(fontWeight: FontWeight.bold)),
                              Expanded(
                                child: Text(
                                  pt,
                                  style: NezTextStyle.bodySmall(color: context.colors.ink, fontSize: 12),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        )),
                    const SizedBox(height: 6),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                      decoration: BoxDecoration(
                        color: context.colors.lavenderDark.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: context.colors.lavenderDark.withValues(alpha: 0.2)),
                      ),
                      child: Row(
                        children: [
                          const Text('🎯 ', style: TextStyle(fontSize: 11)),
                          Expanded(
                            child: Text(
                              'Prelims Focus: $prelimsPointer',
                              style: NezTextStyle.bodySmall(color: context.colors.lavenderDark, fontSize: 11).copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(Icons.arrow_forward_ios_rounded, size: 10, color: context.colors.lavenderDark),
                        ],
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

    final quizData = widgetsContent?['upsc_quiz'] as Map<String, dynamic>?;
    final rawQ = quizData?['question'] as String?;
    final question = (rawQ != null && rawQ.isNotEmpty && rawQ != 'Loading quiz...')
        ? rawQ
        : 'Which Indian state recently launched the Green Energy Corridor Phase II project for renewable energy integration?';
    final rawOpts = quizData?['options'] as List<dynamic>?;
    final options = (rawOpts != null && rawOpts.isNotEmpty)
        ? rawOpts
        : [
            {'label': 'A) Gujarat', 'is_correct': false},
            {'label': 'B) Tamil Nadu', 'is_correct': false},
            {'label': 'C) Rajasthan', 'is_correct': true},
            {'label': 'D) Maharashtra', 'is_correct': false},
          ];
    final explanation = quizData?['explanation'] ?? 'Rajasthan initiated the Green Energy Corridor Phase II project for grid integration of 20GW renewable power.';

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
                    Icon(Icons.quiz_rounded, size: 18, color: context.colors.lavenderDark),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        widgetData.type == WidgetType.dailyQuiz
                            ? 'DAILY PRACTICE QUIZ'
                            : 'CURRENT AFFAIRS & GS QUIZ',
                        style: NezTextStyle.eyebrow(color: context.colors.lavenderDark, fontSize: 10).copyWith(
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
          InkWell(
            onTap: () {
              WidgetDetailModal.show(
                context: context,
                title: question,
                category: 'UPSC Quiz Breakdown',
                icon: Icons.school_rounded,
                iconColor: context.colors.lavenderDark,
                subtitle: 'Explanation & Concept',
                body: explanation,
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
                  Text(
                    'Q: $question',
                    style: NezTextStyle.body(fontSize: 13.5, color: context.colors.ink),
                  ),
                  SizedBox(height: 8),
                  if (options.isEmpty)
                    Text('Loading options...', style: NezTextStyle.bodySmall(color: context.colors.muted, fontSize: 13))
                  else
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: options.map((opt) {
                        final option = opt as Map<String, dynamic>;
                        return _OptionChip(
                          label: option['label'] ?? '',
                          isCorrect: option['is_correct'] ?? false,
                          explanation: explanation,
                          question: question,
                        );
                      }).toList(),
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

class _OptionChip extends StatefulWidget {
  final String label;
  final bool isCorrect;
  final String explanation;
  final String question;

  const _OptionChip({
    required this.label,
    this.isCorrect = false,
    required this.explanation,
    required this.question,
  });

  @override
  State<_OptionChip> createState() => _OptionChipState();
}

class _OptionChipState extends State<_OptionChip> {
  bool _wasTapped = false;

  @override
  Widget build(BuildContext context) {
    final Color bgColor;
    final Color borderColor;
    final Color textColor;

    if (_wasTapped) {
      if (widget.isCorrect) {
        bgColor = context.colors.success.withValues(alpha: 0.15);
        borderColor = context.colors.success;
        textColor = context.colors.success;
      } else {
        bgColor = context.colors.coral.withValues(alpha: 0.15);
        borderColor = context.colors.coral;
        textColor = context.colors.coral;
      }
    } else {
      bgColor = context.colors.card;
      borderColor = context.colors.strokeLight;
      textColor = context.colors.ink;
    }

    return InkWell(
      onTap: () {
        setState(() {
          _wasTapped = true;
        });

        WidgetDetailModal.show(
          context: context,
          title: widget.isCorrect ? "Correct Answer! 🎉" : "Incorrect Option",
          category: 'Quiz Answer Analysis',
          icon: widget.isCorrect ? Icons.check_circle_rounded : Icons.cancel_rounded,
          iconColor: widget.isCorrect ? context.colors.success : context.colors.coral,
          subtitle: 'Selected Option: ${widget.label}',
          body: '${widget.question}\n\nExplanation: ${widget.explanation}',
        );
      },
      borderRadius: BorderRadius.circular(8),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: borderColor),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_wasTapped) ...[
              Icon(
                widget.isCorrect ? Icons.check_circle_rounded : Icons.cancel_rounded,
                size: 13,
                color: textColor,
              ),
              SizedBox(width: 4),
            ],
            Text(
              widget.label,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: _wasTapped ? FontWeight.bold : FontWeight.w500,
                color: textColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
