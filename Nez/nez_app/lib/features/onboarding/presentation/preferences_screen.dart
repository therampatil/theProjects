import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/nez_colors.dart';
import '../../../core/theme/nez_typography.dart';
import '../../../shared/widgets/nez_ui.dart';
import '../../../shared/widgets/nez_staggered_list_item.dart';
import '../data/preferences_provider.dart';

// ─── Category list ────────────────────────────────────────────────────────────
const List<String> kAvailableCategories = [
  'Technology',
  'Business',
  'Laws',
  'Society',
  'Global',
  'Money',
  'Environment',
  'Career',
  'Social',
  'Education',
];

// ─── Emoji per category ───────────────────────────────────────────────────────
const Map<String, String> _kCategoryEmoji = {
  'Technology': '💻',
  'Business': '📊',
  'Laws': '⚖️',
  'Society': '🌐',
  'Global': '🗺️',
  'Money': '💰',
  'Environment': '🌿',
  'Career': '📈',
  'Social': '💬',
  'Education': '🎓',
};

// ─── Local selection state ────────────────────────────────────────────────────
final _localSelectionProvider =
    StateNotifierProvider.autoDispose<_LocalSelectionNotifier, Set<String>>((
      ref,
    ) {
      final saved = ref.watch(preferencesProvider).valueOrNull ?? [];
      return _LocalSelectionNotifier(Set<String>.from(saved));
    });

class _LocalSelectionNotifier extends StateNotifier<Set<String>> {
  _LocalSelectionNotifier(super.initial);

  void toggle(String category) {
    if (state.contains(category)) {
      state = {...state}..remove(category);
    } else {
      state = {...state, category};
    }
  }
}

// ─── Screen ───────────────────────────────────────────────────────────────────
class PreferencesScreen extends ConsumerWidget {
  const PreferencesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(_localSelectionProvider);
    final isSaving = ref.watch(preferencesProvider).isLoading;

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
                          eyebrow: 'STEP 2 OF 3',
                          headline: 'Shape\nyour\nfeed.',
                          subLabel: 'PICK TOPICS',
                        ),
                        // ── Form ─────────────────────────────────────────
                        Container(
                          width: double.infinity,
                          color: context.colors.canvas,
                          padding: EdgeInsets.fromLTRB(24, 28, 24, 36),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              NezSectionChip(label: 'PICK YOUR TOPICS'),
                              SizedBox(height: 10),
                              Text(
                                'What do you\ncare about?',
                                style: NezTextStyle.displayLarge(fontSize: 36),
                              ),
                              SizedBox(height: 6),
                              Text(
                                'Pick at least one topic you care about.',
                                style: NezTextStyle.subtitle(),
                              ),
                              SizedBox(height: 24),
                              // Category chips
                              Wrap(
                                spacing: 10,
                                runSpacing: 10,
                                children: kAvailableCategories.asMap().entries.map((entry) {
                                  final idx = entry.key;
                                  final cat = entry.value;
                                  return NezStaggeredListItem(
                                    index: idx,
                                    child: NezCategoryChip(
                                      label: cat,
                                      emoji: _kCategoryEmoji[cat] ?? '•',
                                      isSelected: selected.contains(cat),
                                      onTap: () => ref
                                          .read(_localSelectionProvider.notifier)
                                          .toggle(cat),
                                    ),
                                  );
                                }).toList(),
                              ),
                              // Live count
                              AnimatedOpacity(
                                opacity: selected.isEmpty ? 0 : 1,
                                duration: const Duration(milliseconds: 200),
                                child: Padding(
                                  padding: EdgeInsets.only(top: 14),
                                  child: Text(
                                    '${selected.length} topic${selected.length == 1 ? '' : 's'} selected',
                                    style: NezTextStyle.bodySmall(
                                      color: context.colors.lavender,
                                      italic: true,
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(height: 28),
                              // Navigation
                              Row(
                                children: [
                                  NezOutlineButton(
                                    label: 'Back',
                                    onPressed: isSaving
                                        ? null
                                        : () => context.go('/signup'),
                                  ),
                                  SizedBox(width: 14),
                                  Expanded(
                                    child: NezPrimaryButton(
                                      label: 'Next',
                                      isLoading: isSaving,
                                      onPressed:
                                          selected.isNotEmpty && !isSaving
                                              ? () => _saveAndNext(
                                                    context,
                                                    ref,
                                                    selected,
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

  Future<void> _saveAndNext(
    BuildContext context,
    WidgetRef ref,
    Set<String> selected,
  ) async {
    await ref.read(preferencesProvider.notifier).save(selected.toList());
    if (context.mounted) context.go('/preferences2');
  }
}
