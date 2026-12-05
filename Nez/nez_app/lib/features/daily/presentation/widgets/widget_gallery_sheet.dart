import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/nez_colors.dart';
import '../../../../core/theme/nez_typography.dart';
import '../../data/daily_widget_models.dart';
import '../../data/daily_widget_provider.dart';
import '../../../../shared/widgets/home_screen_widget_sheet.dart';

void showWidgetGallerySheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => WidgetGallerySheet(),
  );
}

class WidgetGallerySheet extends ConsumerStatefulWidget {
  const WidgetGallerySheet({super.key});

  @override
  ConsumerState<WidgetGallerySheet> createState() => _WidgetGallerySheetState();
}

class _WidgetGallerySheetState extends ConsumerState<WidgetGallerySheet> {
  WidgetCategory? _selectedCategory;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final activeWidgets = ref.watch(dashboardWidgetProvider);
    final activeTypes = activeWidgets.map((w) => w.type).toSet();
    final implementedCatalog = WidgetMeta.catalog.where((w) => w.isImplemented).toList();

    final filteredCatalog = implementedCatalog.where((meta) {
      final matchesCategory = _selectedCategory == null || meta.category == _selectedCategory;
      final matchesQuery = _searchQuery.isEmpty ||
          meta.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          meta.description.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesCategory && matchesQuery;
    }).toList();

    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: BoxDecoration(
        color: context.colors.canvas,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // Drag Handle
          SizedBox(height: 10),
          Container(
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: context.colors.strokeLight,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          SizedBox(height: 14),

          // Header Title
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'WIDGET GALLERY & CATALOG',
                      style: NezTextStyle.eyebrow(color: context.colors.coral, fontSize: 10).copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Explore Available Widgets',
                      style: NezTextStyle.displayLarge(fontSize: 18, color: context.colors.ink),
                    ),
                  ],
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: Icon(Icons.close_rounded, color: context.colors.ink),
                ),
              ],
            ),
          ),

          SizedBox(height: 10),

          // Phone Home Screen Widget Banner
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: InkWell(
              onTap: () => showHomeScreenWidgetSheet(context),
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      context.colors.coral.withValues(alpha: 0.15),
                      context.colors.lavender.withValues(alpha: 0.12),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: context.colors.coral.withValues(alpha: 0.3), width: 1.2),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: context.colors.coral,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.widgets_rounded, color: Colors.white, size: 20),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                'MOBILE HOME SCREEN WIDGET',
                                style: NezTextStyle.eyebrow(color: context.colors.coral, fontSize: 9.5).copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                                decoration: BoxDecoration(
                                  color: context.colors.coral,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: const Text(
                                  'NEW',
                                  style: TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Add headline cards directly on your phone screen',
                            style: NezTextStyle.bodySmall(color: context.colors.ink, fontSize: 11.5),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    Icon(Icons.arrow_forward_ios_rounded, size: 12, color: context.colors.coral),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),

          // Search Field
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              decoration: BoxDecoration(
                color: context.colors.card,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: context.colors.strokeLight),
              ),
              child: TextField(
                controller: _searchController,
                onChanged: (val) => setState(() => _searchQuery = val.trim()),
                style: NezTextStyle.body(fontSize: 14, color: context.colors.ink),
                decoration: InputDecoration(
                  hintText: 'Search widgets... (e.g. UPSC, Crypto, Cricket)',
                  hintStyle: NezTextStyle.hint(fontSize: 13),
                  prefixIcon: Icon(Icons.search_rounded, size: 20, color: context.colors.muted),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: Icon(Icons.clear_rounded, size: 18, color: context.colors.muted),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _searchQuery = '');
                          },
                        )
                      : null,
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ),

          SizedBox(height: 12),

          // 12-Category Scrollable Filter Pills
          SizedBox(
            height: 34,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: 16),
              children: [
                _CategoryChip(
                  label: 'ALL (${implementedCatalog.length})',
                  isSelected: _selectedCategory == null,
                  onTap: () => setState(() => _selectedCategory = null),
                ),
                SizedBox(width: 6),
                ...WidgetCategory.values.map((cat) {
                  final count = implementedCatalog.where((w) => w.category == cat).length;
                  return Padding(
                    padding: EdgeInsets.only(right: 6),
                    child: _CategoryChip(
                      label: '${cat.label} ($count)',
                      isSelected: _selectedCategory == cat,
                      onTap: () => setState(() => _selectedCategory = cat),
                    ),
                  );
                }),
              ],
            ),
          ),

          SizedBox(height: 12),
          Divider(height: 1, color: context.colors.strokeLight),

          // Catalog Items List
          Expanded(
            child: filteredCatalog.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.rocket_launch_rounded, size: 40, color: context.colors.muted),
                        SizedBox(height: 8),
                        Text('Widget coming soon!', style: NezTextStyle.displayLarge(fontSize: 15, color: context.colors.ink)),
                        SizedBox(height: 4),
                        Text('We are working hard to bring this widget to Nez Daily.', style: NezTextStyle.bodySmall(color: context.colors.muted, fontSize: 12), textAlign: TextAlign.center),
                      ],
                    ),
                  )
                : ListView.separated(
                    padding: EdgeInsets.all(16),
                    itemCount: filteredCatalog.length,
                    separatorBuilder: (_, _) => SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final meta = filteredCatalog[index];
                      final isAdded = activeTypes.contains(meta.type);

                      return Container(
                        padding: EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: context.colors.card,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: context.colors.strokeLight),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: context.colors.lavender.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(meta.icon, color: context.colors.lavenderDark, size: 22),
                            ),
                            SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          meta.title,
                                          style: NezTextStyle.displayLarge(fontSize: 14.5, color: context.colors.ink),
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 2),
                                  Text(
                                    meta.description,
                                    style: NezTextStyle.bodySmall(color: context.colors.muted, fontSize: 11.5),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(width: 10),
                            ElevatedButton(
                              onPressed: () {
                                if (isAdded) {
                                  final target = activeWidgets.firstWhere((w) => w.type == meta.type);
                                  ref.read(dashboardWidgetProvider.notifier).removeWidget(target.id);
                                } else {
                                  if (meta.type == WidgetType.weather) {
                                    showDialog(
                                      context: context,
                                      builder: (ctx) {
                                        final ctrl = TextEditingController();
                                        return AlertDialog(
                                          backgroundColor: context.colors.card,
                                          title: Text('Set Location', style: NezTextStyle.displayLarge(fontSize: 18, color: context.colors.ink)),
                                          content: TextField(
                                            controller: ctrl,
                                            autofocus: true,
                                            style: NezTextStyle.body(fontSize: 15, color: context.colors.ink),
                                            decoration: InputDecoration(
                                              hintText: 'Enter city (e.g. Mumbai)',
                                              hintStyle: NezTextStyle.hint(fontSize: 14),
                                            ),
                                          ),
                                          actions: [
                                            TextButton(
                                              onPressed: () => Navigator.pop(ctx),
                                              child: Text('Cancel', style: NezTextStyle.bodySmall(color: context.colors.muted)),
                                            ),
                                            TextButton(
                                              onPressed: () {
                                                final city = ctrl.text.trim();
                                                if (city.isNotEmpty) {
                                                  final notifier = ref.read(dashboardWidgetProvider.notifier);
                                                  notifier.addWidget(meta.type);
                                                  
                                                  // The ID is generated during addWidget based on time. We need to find the latest added widget of this type.
                                                  // It's a bit hacky but it works since we just added it.
                                                  Future.delayed(const Duration(milliseconds: 100), () {
                                                    final widgets = ref.read(dashboardWidgetProvider);
                                                    try {
                                                      final justAdded = widgets.lastWhere((w) => w.type == meta.type);
                                                      notifier.updateWidgetSettings(justAdded.id, {'city': city});
                                                    } catch (_) {}
                                                  });
                                                }
                                                Navigator.pop(ctx);
                                              },
                                              child: Text('Add', style: NezTextStyle.bodySmall(color: context.colors.coral)),
                                            ),
                                          ],
                                        );
                                      },
                                    );
                                  } else {
                                    ref.read(dashboardWidgetProvider.notifier).addWidget(meta.type);
                                  }
                                }
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: isAdded ? context.colors.canvas : context.colors.coral,
                                foregroundColor: isAdded ? context.colors.ink : Colors.white,
                                elevation: 0,
                                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  side: isAdded ? BorderSide(color: context.colors.strokeLight) : BorderSide.none,
                                ),
                              ),
                              child: Text(
                                isAdded ? 'ADDED ✓' : '+ ADD',
                                style: NezTextStyle.eyebrow(
                                  color: isAdded ? context.colors.ink : Colors.white,
                                  fontSize: 9.5,
                                ).copyWith(fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _CategoryChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? context.colors.coral : context.colors.card,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: isSelected ? context.colors.coral : context.colors.strokeLight),
        ),
        child: Text(
          label,
          style: NezTextStyle.eyebrow(
            color: isSelected ? Colors.white : context.colors.ink,
            fontSize: 9.5,
          ).copyWith(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
