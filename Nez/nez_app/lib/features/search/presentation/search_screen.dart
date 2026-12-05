import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/providers/bookmarks_provider.dart';
import '../../../core/theme/nez_colors.dart';
import '../../../core/theme/nez_typography.dart';
import '../../../shared/widgets/nez_shimmer.dart';
import '../../feed/data/feed_provider.dart';
import 'widgets/search_sections.dart';


class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  Timer? _searchDebounce;

  String _query = '';
  String _debouncedQuery = '';
  
  static const _recentsKey = 'nez_recent_searches';
  List<String> _recents = [];

  @override
  void initState() {
    super.initState();
    _loadRecents();
    _controller.addListener(_onQueryChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
  }

  Future<void> _loadRecents() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList(_recentsKey) ?? [];
    if (mounted) {
      setState(() => _recents = saved);
    }
  }

  Future<void> _saveRecents() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_recentsKey, _recents);
  }

  void _onQueryChanged() {
    final trimmed = _controller.text.trim();
    setState(() => _query = trimmed);

    _searchDebounce?.cancel();
    if (trimmed.isEmpty) {
      setState(() => _debouncedQuery = '');
      return;
    }

    _searchDebounce = Timer(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      setState(() => _debouncedQuery = trimmed);
    });
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _applyQuery(String text) {
    final normalized = text.trim();
    _controller.text = normalized;
    _controller.selection = TextSelection.fromPosition(
      TextPosition(offset: normalized.length),
    );
    setState(() {
      _query = normalized;
      _debouncedQuery = normalized;
    });
    _recordRecent(normalized);
    _focusNode.unfocus();
  }

  void _recordRecent(String text) {
    final normalized = text.trim();
    if (normalized.isEmpty) {
      return;
    }
    setState(() {
      _recents.removeWhere(
        (item) => item.toLowerCase() == normalized.toLowerCase(),
      );
      _recents.insert(0, normalized);
      if (_recents.length > 6) {
        _recents.removeLast();
      }
    });
    _saveRecents();
  }

  void _clearRecent(String item) {
    setState(() => _recents.remove(item));
    _saveRecents();
  }

  void _clearAll() {
    setState(() => _recents.clear());
    _saveRecents();
  }

  @override
  Widget build(BuildContext context) {
    final bookmarked = ref.watch(bookmarksProvider);
    final trendingAsync = ref.watch(trendingTopicsProvider);
    final trendingTopics = trendingAsync.value ?? [];
    
    final showResults = _query.isNotEmpty;
    final isDebouncing = showResults && _query != _debouncedQuery;
    final searchResultsAsync = showResults && !isDebouncing
        ? ref.watch(searchArticlesProvider(_debouncedQuery))
        : AsyncValue<List<ApiArticle>>.data([]);

    return Scaffold(
      backgroundColor: context.colors.canvas,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SearchBarSection(
              controller: _controller,
              focusNode: _focusNode,
              onClear: () {
                _controller.clear();
                _focusNode.requestFocus();
              },
              onBack: () => Navigator.of(context).pop(),
              onSubmitted: _applyQuery,
            ),
            Expanded(
              child: showResults
                  ? (isDebouncing
                        ? const _SearchLoadingState()
                        : searchResultsAsync.when(
                            loading: () => const _SearchLoadingState(),
                            error: (_, _) => Center(
                              child: Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 24,
                                ),
                                child: Text(
                                  'Search failed. Please try again.',
                                  style: NezTextStyle.subtitle(),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),
                            data: (results) => SearchResultsBody(
                              query: _query,
                              results: results,
                              bookmarked: bookmarked,
                              ref: ref,
                            ),
                          ))
                  : SearchIdleBody(
                      recents: _recents,
                      trendingTopics: trendingTopics,
                      onRecentTap: _applyQuery,
                      onClearRecent: _clearRecent,
                      onClearAll: _clearAll,
                      onTopicTap: _applyQuery,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchLoadingState extends StatelessWidget {
  const _SearchLoadingState();

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      itemCount: 4,
      itemBuilder: (context, index) {
        return Container(
          margin: EdgeInsets.only(bottom: 16),
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: context.colors.card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: context.colors.strokeLight),
          ),
          child: NezShimmer(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                NezShimmerBlock(width: 80, height: 80, borderRadius: 12),
                SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      NezShimmerBlock(width: double.infinity, height: 16),
                      SizedBox(height: 8),
                      NezShimmerBlock(width: 150, height: 16),
                      SizedBox(height: 12),
                      NezShimmerBlock(width: 100, height: 12),
                    ],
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
