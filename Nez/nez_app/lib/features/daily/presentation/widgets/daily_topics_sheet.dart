import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/nez_colors.dart';
import '../../../../core/theme/nez_typography.dart';
import '../../data/daily_models.dart';
import '../../data/daily_provider.dart';

class DailyTopicsSheet extends ConsumerStatefulWidget {
  final List<String> currentSelectedTopics;

  const DailyTopicsSheet({
    super.key,
    required this.currentSelectedTopics,
  });

  @override
  ConsumerState<DailyTopicsSheet> createState() => _DailyTopicsSheetState();
}

class _DailyTopicsSheetState extends ConsumerState<DailyTopicsSheet> {
  late List<String> _selectedTopics;
  String _searchQuery = '';
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _selectedTopics = List<String>.from(widget.currentSelectedTopics);
  }

  void _toggleTopic(String topicId) {
    setState(() {
      if (_selectedTopics.contains(topicId)) {
        _selectedTopics.remove(topicId);
      } else {
        _selectedTopics.add(topicId);
      }
    });
  }

  Future<void> _savePreferences() async {
    if (_selectedTopics.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please select at least one topic for your edition.')),
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      await updateDailyTopics(ref, _selectedTopics);
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Your Nez Daily edition has been updated!')),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update topics: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final topicsAsync = ref.watch(dailyTopicsProvider);

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85,
      ),
      decoration: BoxDecoration(
        color: context.colors.canvas,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // Drag Handle bar
          SizedBox(height: 12),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: context.colors.muted.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          SizedBox(height: 16),

          // Header Title
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Personalize Your Edition',
                      style: NezTextStyle.displayLarge(fontSize: 20),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Select topics to curate your Nez Daily newspaper',
                      style: NezTextStyle.bodySmall(color: context.colors.muted, fontSize: 13),
                    ),
                  ],
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: Icon(Icons.close_rounded),
                ),
              ],
            ),
          ),
          SizedBox(height: 12),

          // Search Filter Bar
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 24),
            child: TextField(
              onChanged: (val) => setState(() => _searchQuery = val.trim().toLowerCase()),
              decoration: InputDecoration(
                hintText: 'Search 30+ topics (e.g. AI, Space, Finance)...',
                prefixIcon: Icon(Icons.search_rounded, size: 20, color: context.colors.muted),
                filled: true,
                fillColor: context.colors.card,
                contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: context.colors.strokeLight),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: context.colors.strokeLight),
                ),
              ),
            ),
          ),
          SizedBox(height: 12),

          // Topics Catalog Grouped by Category
          Expanded(
            child: topicsAsync.when(
              loading: () => Center(child: CircularProgressIndicator(color: context.colors.coral)),
              error: (e, _) => Center(child: Text('Error loading topics: $e')),
              data: (allTopics) {
                final filtered = allTopics.where((t) {
                  return t.name.toLowerCase().contains(_searchQuery) ||
                      t.id.toLowerCase().contains(_searchQuery) ||
                      t.group.toLowerCase().contains(_searchQuery);
                }).toList();

                if (filtered.isEmpty) {
                  return Center(child: Text('No topics match your search.'));
                }

                // Group topics by group string
                final groups = <String, List<DailyTopic>>{};
                for (var t in filtered) {
                  groups.putIfAbsent(t.group, () => []).add(t);
                }

                return ListView(
                  padding: EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                  children: groups.entries.map((entry) {
                    final groupName = entry.key;
                    final groupTopics = entry.value;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: EdgeInsets.symmetric(vertical: 8),
                          child: Text(
                            groupName.toUpperCase(),
                            style: NezTextStyle.eyebrow(color: context.colors.coral, fontSize: 11),
                          ),
                        ),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: groupTopics.map((topic) {
                            final isSelected = _selectedTopics.contains(topic.id);
                            return FilterChip(
                              selected: isSelected,
                              label: Text('${topic.emoji}  ${topic.name}'),
                              labelStyle: NezTextStyle.bodySmall(
                                color: isSelected ? context.colors.canvas : context.colors.ink,
                                fontSize: 13,
                              ),
                              selectedColor: context.colors.ink,
                              backgroundColor: context.colors.card,
                              side: BorderSide(
                                color: isSelected ? context.colors.ink : context.colors.strokeLight,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                              onSelected: (_) => _toggleTopic(topic.id),
                            );
                          }).toList(),
                        ),
                        SizedBox(height: 16),
                      ],
                    );
                  }).toList(),
                );
              },
            ),
          ),

          // Bottom Action Button
          SafeArea(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _savePreferences,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: context.colors.coral,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: _isSaving
                      ? SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : Text(
                          'Save Edition Preferences (${_selectedTopics.length} selected)',
                          style: NezTextStyle.body(fontSize: 15, color: Colors.white).copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
