import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/nez_colors.dart';
import '../../../core/theme/nez_typography.dart';
import '../../../core/providers/bookmarks_provider.dart';
import '../../feed/data/feed_provider.dart';
import '../../feed/presentation/widgets/headline_card.dart';
import '../../../shared/widgets/nez_error_state.dart';

class BookmarksScreen extends ConsumerStatefulWidget {
  const BookmarksScreen({super.key});

  @override
  ConsumerState<BookmarksScreen> createState() => _BookmarksScreenState();
}

class _BookmarksScreenState extends ConsumerState<BookmarksScreen> {
  String _searchQuery = '';
  bool _isSearching = false;
  bool _isNewestFirst = true;

  @override
  Widget build(BuildContext context) {
    final bookmarksAsync = ref.watch(bookmarkedArticlesProvider);

    return Scaffold(
      backgroundColor: context.colors.canvas,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return bookmarksAsync.when(
              loading: () => Center(
                child: CircularProgressIndicator(
                  color: context.colors.coral,
                  strokeWidth: 2.5,
                ),
              ),
              error: (e, _) => _BookmarksErrorState(
                onRetry: () =>
                    ref.read(bookmarkedArticlesProvider.notifier).load(),
              ),
              data: (savedData) {
                var saved = List<ApiArticle>.from(savedData);
                
                // Filter
                if (_searchQuery.trim().isNotEmpty) {
                  final q = _searchQuery.trim().toLowerCase();
                  saved = saved.where((a) => a.title.toLowerCase().contains(q) || (a.overview?.toLowerCase().contains(q) ?? false)).toList();
                }
                
                // Sort
                saved.sort((a, b) {
                  if (a.publishedAt == null || b.publishedAt == null) return 0;
                  return _isNewestFirst 
                      ? b.publishedAt!.compareTo(a.publishedAt!) 
                      : a.publishedAt!.compareTo(b.publishedAt!);
                });

                if (saved.isEmpty && _searchQuery.isEmpty) {
                  return _BookmarksEmptyState(constraints: constraints);
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Header ──────────────────────────────────────────────
                    _BookmarksHeader(
                      count: saved.length,
                      isSearching: _isSearching,
                      searchQuery: _searchQuery,
                      isNewestFirst: _isNewestFirst,
                      onSearchToggle: () {
                        setState(() {
                          _isSearching = !_isSearching;
                          if (!_isSearching) _searchQuery = '';
                        });
                      },
                      onSearchChanged: (val) => setState(() => _searchQuery = val),
                      onFilterToggle: () => setState(() => _isNewestFirst = !_isNewestFirst),
                    ),
                    SizedBox(height: 8),
                    // ── List ─────────────────────────────────────────────────
                    Expanded(
                      child: ListView.separated(
                        physics: BouncingScrollPhysics(),
                        padding: EdgeInsets.fromLTRB(24, 4, 24, 48),
                        itemCount: saved.length,
                        separatorBuilder: (_, _) =>
                            SizedBox(height: 16),
                        itemBuilder: (context, i) {
                          final article = saved[i];
                          return SizedBox(
                            height: 540,
                            child: HeadlineCard(
                              article: article,
                              index: i,
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}

// ── Header ─────────────────────────────────────────────────────────────────────

class _BookmarksHeader extends StatelessWidget {
  const _BookmarksHeader({
    required this.count,
    required this.isSearching,
    required this.searchQuery,
    required this.isNewestFirst,
    required this.onSearchToggle,
    required this.onSearchChanged,
    required this.onFilterToggle,
  });

  final int count;
  final bool isSearching;
  final String searchQuery;
  final bool isNewestFirst;
  final VoidCallback onSearchToggle;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onFilterToggle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(24, 20, 24, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              width: 42,
              height: 42,
              margin: EdgeInsets.only(right: 16, bottom: 4),
              decoration: BoxDecoration(
                color: context.colors.card,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: context.colors.strokeLight, width: 1.5),
              ),
              child: Icon(Icons.arrow_back_rounded, color: context.colors.ink, size: 20),
            ),
          ),
          if (isSearching)
            Expanded(
              child: Container(
                height: 42,
                decoration: BoxDecoration(
                  color: context.colors.card,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: context.colors.strokeLight, width: 1.5),
                ),
                padding: EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: [
                    Icon(Icons.search_rounded, size: 18, color: context.colors.muted),
                    SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        autofocus: true,
                        onChanged: onSearchChanged,
                        style: NezTextStyle.body(fontSize: 14),
                        decoration: InputDecoration(
                          hintText: 'Search bookmarks...',
                          hintStyle: NezTextStyle.subtitle(fontSize: 14),
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.only(bottom: 2),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'SAVED',
                    style: NezTextStyle.eyebrow(color: context.colors.muted, fontSize: 10),
                  ),
                  SizedBox(height: 2),
                  Text('Bookmarks', style: NezTextStyle.displayLarge(fontSize: 24)),
                ],
              ),
            ),

          if (!isSearching)
            GestureDetector(
              onTap: onFilterToggle,
              child: Container(
                width: 42,
                height: 42,
                margin: EdgeInsets.only(right: 10),
                decoration: BoxDecoration(
                  color: isNewestFirst ? context.colors.card : context.colors.yellow,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: context.colors.strokeLight, width: 1.5),
                ),
                child: Center(
                  child: Icon(
                    isNewestFirst ? Icons.filter_list_rounded : Icons.filter_list_off_rounded,
                    size: 20,
                    color: isNewestFirst ? context.colors.ink : const Color(0xFF1A1A2E),
                  ),
                ),
              ),
            ),
          GestureDetector(
            onTap: onSearchToggle,
            child: Container(
              width: 42,
              height: 42,
              margin: EdgeInsets.only(left: isSearching ? 10 : 0),
              decoration: BoxDecoration(
                color: isSearching ? context.colors.ink : context.colors.card,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: context.colors.strokeLight, width: 1.5),
              ),
              child: Center(
                child: Icon(
                  isSearching ? Icons.close_rounded : Icons.search_rounded,
                  size: 20,
                  color: isSearching ? Colors.white : context.colors.ink,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}


// ── Empty State ────────────────────────────────────────────────────────────────

class _BookmarksEmptyState extends StatelessWidget {
  const _BookmarksEmptyState({required this.constraints});
  final BoxConstraints constraints;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: ClampingScrollPhysics(),
      padding: EdgeInsets.symmetric(vertical: 24),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: constraints.maxHeight - 48),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 42,
                      height: 42,
                      margin: EdgeInsets.only(top: 4, right: 16),
                      decoration: BoxDecoration(
                        color: context.colors.card,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: context.colors.strokeLight, width: 1.5),
                      ),
                      child: Icon(Icons.arrow_back_rounded, color: context.colors.ink, size: 20),
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'SAVED',
                          style: NezTextStyle.eyebrow(
                              color: context.colors.muted, fontSize: 10),
                        ),
                        SizedBox(height: 2),
                        Text('Bookmarks',
                            style: NezTextStyle.displayLarge(fontSize: 24)),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: constraints.maxHeight * 0.18),
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset(
                      'assets/images/empty_bookmarks.png',
                      width: 160,
                      height: 160,
                      fit: BoxFit.contain,
                    ),
                    SizedBox(height: 16),
                    Text('No Bookmarks Yet',
                        style: NezTextStyle.displayLarge(fontSize: 22)),
                    SizedBox(height: 8),
                    Text(
                      'Tap the bookmark icon on any\narticle to save it here.',
                      textAlign: TextAlign.center,
                      style: NezTextStyle.subtitle(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Error State ────────────────────────────────────────────────────────────────

class _BookmarksErrorState extends StatelessWidget {
  const _BookmarksErrorState({required this.onRetry});
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return NezErrorState(
      message: 'Failed to load bookmarks.\nPull down to refresh or tap retry.',
      onRetry: onRetry,
    );
  }
}
