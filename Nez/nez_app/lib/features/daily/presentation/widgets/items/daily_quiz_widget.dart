import 'package:flutter/material.dart';
import '../../../../../core/theme/nez_colors.dart';
import '../../../../../core/theme/nez_typography.dart';
import '../../../data/daily_widget_models.dart';

class DailyQuizWidget extends StatefulWidget {
  final DashboardWidget widgetData;
  final Map<String, dynamic>? widgetsContent;
  final VoidCallback? onDelete;

  const DailyQuizWidget({
    super.key,
    required this.widgetData,
    this.widgetsContent,
    this.onDelete,
  });

  @override
  State<DailyQuizWidget> createState() => _DailyQuizWidgetState();
}

class _DailyQuizWidgetState extends State<DailyQuizWidget> {
  int _currentIndex = 0;
  int? _selectedOptionIndex;
  int _score = 0;
  bool _quizCompleted = false;

  final List<Map<String, dynamic>> _fallbackQuestions = [
    {
      'category': 'CURRENT AFFAIRS',
      'question': 'Which Indian state recently launched the Green Energy Corridor Phase II project for grid integration of renewable energy?',
      'options': [
        {'label': 'A) Gujarat', 'is_correct': false},
        {'label': 'B) Tamil Nadu', 'is_correct': false},
        {'label': 'C) Rajasthan', 'is_correct': true},
        {'label': 'D) Maharashtra', 'is_correct': false},
      ],
      'explanation': 'Rajasthan initiated the Green Energy Corridor Phase II project to evacuate 13 GW of renewable power into the national grid.',
    },
    {
      'category': 'SCIENCE & ASTRONOMY',
      'question': 'Which space agency developed the James Webb Space Telescope (JWST) in primary partnership with ESA and CSA?',
      'options': [
        {'label': 'A) ISRO', 'is_correct': false},
        {'label': 'B) NASA', 'is_correct': true},
        {'label': 'C) Roscosmos', 'is_correct': false},
        {'label': 'D) JAXA', 'is_correct': false},
      ],
      'explanation': 'NASA led JWST development as its flagship astrophysics mission alongside European and Canadian space agencies.',
    },
    {
      'category': 'INDIAN POLITY',
      'question': 'Which Article of the Indian Constitution directs the state to secure a Uniform Civil Code (UCC) for all citizens?',
      'options': [
        {'label': 'A) Article 40', 'is_correct': false},
        {'label': 'B) Article 44', 'is_correct': true},
        {'label': 'C) Article 48', 'is_correct': false},
        {'label': 'D) Article 50', 'is_correct': false},
      ],
      'explanation': 'Article 44 in Part IV (Directive Principles of State Policy) directs the state to endeavor to secure a Uniform Civil Code.',
    },
    {
      'category': 'ECONOMICS & FINANCE',
      'question': 'What is the benchmark interest rate at which the Reserve Bank of India (RBI) lends short-term funds to commercial banks?',
      'options': [
        {'label': 'A) Reverse Repo Rate', 'is_correct': false},
        {'label': 'B) Repo Rate', 'is_correct': true},
        {'label': 'C) Cash Reserve Ratio (CRR)', 'is_correct': false},
        {'label': 'D) Statutory Liquidity Ratio (SLR)', 'is_correct': false},
      ],
      'explanation': 'The Repo Rate (Repurchasing Option) is the benchmark policy interest rate set by the RBI Monetary Policy Committee.',
    },
    {
      'category': 'ENVIRONMENT & GEOGRAPHY',
      'question': 'Under which international convention are globally important wetlands designated to protect waterbird habitats and biodiversity?',
      'options': [
        {'label': 'A) Ramsar Convention', 'is_correct': true},
        {'label': 'B) Kyoto Protocol', 'is_correct': false},
        {'label': 'C) Paris Agreement', 'is_correct': false},
        {'label': 'D) Basel Convention', 'is_correct': false},
      ],
      'explanation': 'The Ramsar Convention on Wetlands was signed in Ramsar, Iran in 1971 to promote conservation and sustainable wetland usage.',
    },
  ];

  List<Map<String, dynamic>> _getQuestions() {
    final rawList = widget.widgetsContent?['daily_quiz']?['questions'] as List<dynamic>?;
    if (rawList != null && rawList.isNotEmpty) {
      return rawList.map((q) => Map<String, dynamic>.from(q as Map)).toList();
    }
    // Also check single question from upsc_quiz as first question if available
    final singleQuiz = widget.widgetsContent?['upsc_quiz'] as Map<String, dynamic>?;
    if (singleQuiz != null && singleQuiz['question'] != null) {
      final list = List<Map<String, dynamic>>.from(_fallbackQuestions);
      list[0] = {
        'category': 'CURRENT AFFAIRS',
        'question': singleQuiz['question'],
        'options': singleQuiz['options'] ?? list[0]['options'],
        'explanation': singleQuiz['explanation'] ?? list[0]['explanation'],
      };
      return list;
    }
    return _fallbackQuestions;
  }

  void _handleOptionSelect(int index, bool isCorrect) {
    if (_selectedOptionIndex != null) return; // Already answered this question

    setState(() {
      _selectedOptionIndex = index;
      if (isCorrect) {
        _score++;
      }
    });
  }

  void _nextQuestion(int totalQuestions) {
    if (_currentIndex < totalQuestions - 1) {
      setState(() {
        _currentIndex++;
        _selectedOptionIndex = null;
      });
    } else {
      setState(() {
        _quizCompleted = true;
      });
    }
  }

  void _restartQuiz() {
    setState(() {
      _currentIndex = 0;
      _selectedOptionIndex = null;
      _score = 0;
      _quizCompleted = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final questions = _getQuestions();
    final total = questions.length;
    final currentQ = questions[_currentIndex.clamp(0, total - 1)];
    final options = (currentQ['options'] as List<dynamic>?) ?? [];
    final explanation = currentQ['explanation'] as String? ?? 'Explanation available upon completion.';
    final category = (currentQ['category'] as String? ?? 'GENERAL KNOWLEDGE').toUpperCase();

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
          // Header Row (Zero Overflow Safe)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Icon(Icons.quiz_rounded, size: 18, color: context.colors.coral),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'DAILY GENERAL QUIZ',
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
              const SizedBox(width: 8),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                    decoration: BoxDecoration(
                      color: context.colors.coral.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      _quizCompleted ? 'COMPLETED' : 'Q ${_currentIndex + 1}/$total',
                      style: NezTextStyle.eyebrow(color: context.colors.coral, fontSize: 9).copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                    decoration: BoxDecoration(
                      color: context.colors.success.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '★ $_score',
                      style: NezTextStyle.eyebrow(color: context.colors.success, fontSize: 9).copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  if (widget.onDelete != null) ...[
                    const SizedBox(width: 6),
                    GestureDetector(
                      onTap: widget.onDelete,
                      child: Icon(Icons.close_rounded, size: 16, color: context.colors.muted),
                    ),
                  ],
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),

          if (_quizCompleted) ...[
            // Completed Screen
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: context.colors.canvas,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                children: [
                  const Text('🎉', style: TextStyle(fontSize: 32)),
                  const SizedBox(height: 6),
                  Text(
                    'Quiz Completed!',
                    style: NezTextStyle.displayLarge(fontSize: 16, color: context.colors.ink),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'You scored $_score out of $total questions',
                    style: NezTextStyle.body(fontSize: 13, color: context.colors.coral).copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _score == total
                        ? 'Flawless score! Outstanding general knowledge.'
                        : _score >= 3
                            ? 'Great job! You are sharp on daily facts and news.'
                            : 'Good effort! Review the concepts and sharpen your knowledge.',
                    textAlign: TextAlign.center,
                    style: NezTextStyle.bodySmall(fontSize: 11.5, color: context.colors.muted),
                  ),
                  const SizedBox(height: 14),
                  ElevatedButton.icon(
                    onPressed: _restartQuiz,
                    icon: const Icon(Icons.refresh_rounded, size: 16),
                    label: const Text('RESTART QUIZ'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: context.colors.coral,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      textStyle: NezTextStyle.eyebrow(color: Colors.white, fontSize: 10.5).copyWith(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
          ] else ...[
            // Active Question Container
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: context.colors.canvas,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: context.colors.coral.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          category,
                          style: NezTextStyle.eyebrow(color: context.colors.coral, fontSize: 8.5).copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        'Tap an option to answer',
                        style: NezTextStyle.bodySmall(color: context.colors.muted, fontSize: 10),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Q${_currentIndex + 1}. ${currentQ['question']}',
                    style: NezTextStyle.body(fontSize: 13, color: context.colors.ink).copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Option Tiles
                  ...options.asMap().entries.map((entry) {
                    final index = entry.key;
                    final opt = entry.value as Map<String, dynamic>;
                    final label = opt['label'] as String? ?? '';
                    final isCorrect = opt['is_correct'] as bool? ?? false;
                    final isSelected = _selectedOptionIndex == index;
                    final hasAnswered = _selectedOptionIndex != null;

                    Color tileBg = context.colors.card;
                    Color tileBorder = context.colors.strokeLight;
                    Color textColor = context.colors.ink;
                    IconData? statusIcon;
                    Color iconColor = Colors.transparent;

                    if (hasAnswered) {
                      if (isSelected) {
                        if (isCorrect) {
                          tileBg = context.colors.success.withValues(alpha: 0.12);
                          tileBorder = context.colors.success;
                          textColor = context.colors.success;
                          statusIcon = Icons.check_circle_rounded;
                          iconColor = context.colors.success;
                        } else {
                          tileBg = context.colors.coral.withValues(alpha: 0.12);
                          tileBorder = context.colors.coral;
                          textColor = context.colors.coral;
                          statusIcon = Icons.cancel_rounded;
                          iconColor = context.colors.coral;
                        }
                      } else if (isCorrect) {
                        // Reveal correct answer if user got it wrong
                        tileBg = context.colors.success.withValues(alpha: 0.08);
                        tileBorder = context.colors.success.withValues(alpha: 0.5);
                        textColor = context.colors.success;
                        statusIcon = Icons.check_circle_outline_rounded;
                        iconColor = context.colors.success;
                      }
                    }

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: InkWell(
                        onTap: () => _handleOptionSelect(index, isCorrect),
                        borderRadius: BorderRadius.circular(10),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                          decoration: BoxDecoration(
                            color: tileBg,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: tileBorder, width: isSelected ? 1.4 : 1),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  label,
                                  style: NezTextStyle.body(fontSize: 12.5, color: textColor).copyWith(
                                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                  ),
                                ),
                              ),
                              if (statusIcon != null) ...[
                                const SizedBox(width: 6),
                                Icon(statusIcon, size: 16, color: iconColor),
                              ],
                            ],
                          ),
                        ),
                      ),
                    );
                  }),

                  // Explanation Box (Appears after answer)
                  if (_selectedOptionIndex != null) ...[
                    const SizedBox(height: 6),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: context.colors.card,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: context.colors.strokeLight),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.lightbulb_rounded, size: 14, color: context.colors.coral),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  'KEY CONCEPT & EXPLANATION',
                                  style: NezTextStyle.eyebrow(color: context.colors.coral, fontSize: 8.5).copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 1,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            explanation,
                            style: NezTextStyle.bodySmall(fontSize: 11.5, color: context.colors.ink),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Align(
                      alignment: Alignment.centerRight,
                      child: ElevatedButton(
                        onPressed: () => _nextQuestion(total),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: context.colors.coral,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                          minimumSize: const Size(0, 32),
                        ),
                        child: Text(
                          _currentIndex < total - 1 ? 'NEXT QUESTION →' : 'SEE RESULTS 🏆',
                          style: NezTextStyle.eyebrow(color: Colors.white, fontSize: 9.5).copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
