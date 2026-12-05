import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/nez_colors.dart';
import '../../../core/theme/nez_typography.dart';
import '../../../shared/widgets/nez_ui.dart';
import '../../../shared/widgets/nez_staggered_list_item.dart';
import '../data/preferences2_provider.dart';
import '../../auth/data/auth_provider.dart';

// ─── Options ──────────────────────────────────────────────────────────────────
const Map<String, String> kGoalOptions = {
  'job': '💼 Get a job / internship',
  'opportunities': '🚀 Find opportunities (internships, events, startups)',
  'skills': '📈 Build skills for my future',
  'awareness': '🧠 Understand what\'s happening in the world',
  'exams': '🎯 Prepare for exams / academics',
};

const Map<String, String> kFieldOptions = {
  'tech': '💻 Tech / Software / AI',
  'business': '📊 Business / Finance / Consulting',
  'design': '🎨 Design / Creative',
  'government': '🏛️ Government / UPSC / Policy',
  'engineering': '🔬 Core Engineering / Science',
  'exploring': '🤔 Still exploring',
};

// ─── Local state ──────────────────────────────────────────────────────────────
final _selectedGoalProvider =
    StateProvider.autoDispose<String?>((ref) => null);
final _selectedFieldProvider =
    StateProvider.autoDispose<String?>((ref) => null);

// ─── Screen ───────────────────────────────────────────────────────────────────
class Preferences2Screen extends ConsumerWidget {
  const Preferences2Screen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedGoal = ref.watch(_selectedGoalProvider);
    final selectedField = ref.watch(_selectedFieldProvider);
    final isSaving = ref.watch(preferences2Provider).isLoading;
    final canProceed =
        selectedGoal != null && selectedField != null && !isSaving;

    return Scaffold(
      backgroundColor: context.colors.canvas,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              physics: BouncingScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: 430),
                    child: Column(
                      children: [
                        // ── Hero ─────────────────────────────────────────
                        NezHeroPanel(
                          eyebrow: 'STEP 3 OF 3',
                          headline: 'Tell us\na little\nmore.',
                          subLabel: 'ALMOST DONE',
                        ),
                        // ── Form ─────────────────────────────────────────
                        Container(
                          width: double.infinity,
                          color: context.colors.canvas,
                          padding: EdgeInsets.fromLTRB(24, 28, 24, 36),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              NezSectionChip(label: 'PERSONALIZE'),
                              SizedBox(height: 10),
                              Text(
                                'Help us\npersonalize\nyour experience.',
                                style: NezTextStyle.displayMedium(),
                              ),
                              SizedBox(height: 32),

                              // ── Question 1 ──────────────────────────────
                              NezQuestionLabel(
                                number: '01',
                                text:
                                    'What are you trying to achieve right now?',
                              ),
                              SizedBox(height: 14),
                              ...kGoalOptions.entries.toList().asMap().entries.map(
                                (entry) => NezStaggeredListItem(
                                  index: entry.key,
                                  child: NezOptionTile(
                                    label: entry.value.value,
                                    isSelected: selectedGoal == entry.value.key,
                                    onTap: () => ref
                                        .read(_selectedGoalProvider.notifier)
                                        .state = entry.value.key,
                                  ),
                                ),
                              ),
                              SizedBox(height: 24),

                              // ── Question 2 ──────────────────────────────
                              NezQuestionLabel(
                                number: '02',
                                text:
                                    'Which field are you most interested in?',
                              ),
                              SizedBox(height: 14),
                              ...kFieldOptions.entries.toList().asMap().entries.map(
                                (entry) => NezStaggeredListItem(
                                  index: entry.key + kGoalOptions.length,
                                  child: NezOptionTile(
                                    label: entry.value.value,
                                    isSelected: selectedField == entry.value.key,
                                    onTap: () => ref
                                        .read(_selectedFieldProvider.notifier)
                                        .state = entry.value.key,
                                  ),
                                ),
                              ),
                              SizedBox(height: 32),

                              // ── Navigation ──────────────────────────────
                              Row(
                                children: [
                                  NezOutlineButton(
                                    label: 'Back',
                                    onPressed: isSaving
                                        ? null
                                        : () => context.go('/preferences'),
                                  ),
                                  SizedBox(width: 14),
                                  Expanded(
                                    child: NezPrimaryButton(
                                      label: 'Get Started',
                                      isLoading: isSaving,
                                      onPressed: canProceed
                                          ? () => _save(
                                                context,
                                                ref,
                                                selectedGoal,
                                                selectedField,
                                              )
                                          : null,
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
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _save(
    BuildContext context,
    WidgetRef ref,
    String goal,
    String field,
  ) async {
    await ref.read(preferences2Provider.notifier).save(goal, field);
    ref.read(needsPreferencesProvider.notifier).state = false;
    if (context.mounted) context.go('/home');
  }
}
