import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/nez_colors.dart';
import '../../../core/theme/nez_typography.dart';
import '../../../shared/widgets/nez_page_header.dart';
import '../../../shared/widgets/nez_shimmer.dart';
import '../../../shared/widgets/nez_staggered_list_item.dart';
import '../data/daily_models.dart';
import '../data/daily_provider.dart';
import '../data/daily_widget_models.dart';
import '../data/daily_widget_provider.dart';
import '../data/daily_templates.dart';
import 'widgets/items/weather_aqi_widget.dart';
import 'widgets/items/daily_quote_widget.dart';
import 'widgets/items/stock_market_widget.dart';
import 'widgets/items/startup_funding_widget.dart';
import 'widgets/items/current_affairs_widget.dart';
import 'widgets/items/learn_today_widget.dart';
import 'widgets/items/movie_ott_widget.dart';
import 'widgets/items/sports_cricket_widget.dart';
import 'widgets/items/job_alerts_widget.dart';
import 'widgets/items/daily_quiz_widget.dart';
import 'widgets/items/smart_generic_widget.dart';
import 'widgets/widget_gallery_sheet.dart';
import 'widgets/template_selector_modal.dart';
import 'widgets/daily_skeleton.dart';

class NezDailyScreen extends ConsumerStatefulWidget {
  const NezDailyScreen({super.key});

  @override
  ConsumerState<NezDailyScreen> createState() => _NezDailyScreenState();
}

class _NezDailyScreenState extends ConsumerState<NezDailyScreen> {
  bool _isEditMode = false;
  bool _isPersonalizing = false;

  void _applyTemplateWithAnimation(DashboardTemplate template) async {
    setState(() {
      _isPersonalizing = true;
    });
    
    // Small loading animation as requested
    await Future.delayed(const Duration(milliseconds: 1500));
    
    if (!mounted) return;
    ref.read(dashboardWidgetProvider.notifier).applyTemplate(template);
    
    setState(() {
      _isPersonalizing = false;
    });
  }

  Widget _buildWidgetInstance(DashboardWidget widgetData, DailyEdition edition, Map<String, dynamic>? widgetsContent) {
    final onDelete = _isEditMode
        ? () => ref.read(dashboardWidgetProvider.notifier).removeWidget(widgetData.id)
        : null;

    switch (widgetData.type) {
      case WidgetType.weather:
        return WeatherAqiWidget(key: ValueKey(widgetData.id), widgetData: widgetData, widgetsContent: widgetsContent, onDelete: onDelete);
      case WidgetType.quote:
      case WidgetType.wishes:
        return DailyQuoteWidget(key: ValueKey(widgetData.id), widgetData: widgetData, widgetsContent: widgetsContent, onDelete: onDelete);
      case WidgetType.stockMarket:
      case WidgetType.stockWatchlist:
      case WidgetType.goldPrice:
      case WidgetType.silverPrice:
      case WidgetType.cryptoPrices:
        return StockMarketWidget(key: ValueKey(widgetData.id), widgetData: widgetData, widgetsContent: widgetsContent, onDelete: onDelete);
      case WidgetType.startups:
      case WidgetType.fundingRounds:
      case WidgetType.founderStories:
        return StartupFundingWidget(key: ValueKey(widgetData.id), widgetData: widgetData, widgetsContent: widgetsContent, onDelete: onDelete);
      case WidgetType.currentAffairs:
      case WidgetType.upsc:
      case WidgetType.govtExams:
        return CurrentAffairsWidget(key: ValueKey(widgetData.id), widgetData: widgetData, widgetsContent: widgetsContent, onDelete: onDelete);
      case WidgetType.dailyQuiz:
        return DailyQuizWidget(key: ValueKey(widgetData.id), widgetData: widgetData, widgetsContent: widgetsContent, onDelete: onDelete);
      case WidgetType.learnToday:
      case WidgetType.didYouKnow:
      case WidgetType.scienceFacts:
      case WidgetType.spaceTech:
        return LearnTodayWidget(key: ValueKey(widgetData.id), widgetData: widgetData, widgetsContent: widgetsContent, onDelete: onDelete);
      case WidgetType.moviesOtt:
      case WidgetType.movieRecommendations:
        return MovieOttWidget(key: ValueKey(widgetData.id), widgetData: widgetData, widgetsContent: widgetsContent, onDelete: onDelete);
      case WidgetType.sportsCricket:
      case WidgetType.liveScores:
        return SportsCricketWidget(key: ValueKey(widgetData.id), widgetData: widgetData, widgetsContent: widgetsContent, onDelete: onDelete);
      case WidgetType.jobAlerts:
      case WidgetType.internships:
        return JobAlertsWidget(key: ValueKey(widgetData.id), widgetData: widgetData, widgetsContent: widgetsContent, onDelete: onDelete);
      default:
        return SmartGenericWidget(key: ValueKey(widgetData.id), widgetData: widgetData, widgetsContent: widgetsContent, onDelete: onDelete);
    }
  }

  @override
  Widget build(BuildContext context) {
    final editionAsync = ref.watch(dailyEditionProvider);
    final activeWidgets = ref.watch(dashboardWidgetProvider);
    final widgetsContentAsync = ref.watch(allWidgetsContentProvider);
    final widgetsContent = widgetsContentAsync.valueOrNull;

    return Scaffold(
      backgroundColor: context.colors.canvas,
      body: SafeArea(
        child: editionAsync.when(
          loading: () => DailySkeleton(),
          error: (e, _) => Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.dashboard_customize_rounded, size: 48, color: context.colors.coral),
                  SizedBox(height: 12),
                  Text('Failed to load dashboard data', style: NezTextStyle.displayLarge(fontSize: 18)),
                  SizedBox(height: 8),
                  Text(e.toString(), textAlign: TextAlign.center, style: NezTextStyle.bodySmall(color: context.colors.muted)),
                  SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => ref.refresh(dailyEditionProvider),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: context.colors.coral,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text('RETRY'),
                  ),
                ],
              ),
            ),
          ),
          data: (edition) {
            return RefreshIndicator(
              color: context.colors.coral,
              backgroundColor: context.colors.card,
              onRefresh: () async {
                await refreshDailyEdition(ref);
              },
              child: SingleChildScrollView(
                physics: AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 12),

                    // 1. Page Header
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: NezPageHeader(
                        eyebrow: 'PERSONAL INFORMATION OS',
                        title: 'Nez Daily',
                        trailing: Padding(
                          padding: EdgeInsets.only(right: 8),
                          child: Image.asset(
                            'assets/images/nez_logo.png',
                            height: 28,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 12),

                    // 2. Control Toolbar (Templates / Add / Edit Layout)
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => showTemplateSelectorModal(context),
                              icon: Icon(Icons.dashboard_outlined, size: 16),
                              label: Text('TEMPLATES'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: context.colors.ink,
                                side: BorderSide(color: context.colors.strokeLight),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                padding: EdgeInsets.symmetric(vertical: 10),
                                textStyle: NezTextStyle.eyebrow(color: context.colors.ink, fontSize: 10).copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => showWidgetGallerySheet(context),
                              icon: Icon(Icons.grid_view_rounded, size: 16),
                              label: Text('+ WIDGET'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: context.colors.ink,
                                side: BorderSide(color: context.colors.strokeLight),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                padding: EdgeInsets.symmetric(vertical: 10),
                                textStyle: NezTextStyle.eyebrow(color: context.colors.ink, fontSize: 10).copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () {
                                setState(() {
                                  _isEditMode = !_isEditMode;
                                });
                              },
                              icon: Icon(
                                _isEditMode ? Icons.check_circle_rounded : Icons.swap_vert_rounded,
                                size: 16,
                              ),
                              label: Text(_isEditMode ? 'DONE' : 'EDIT'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: _isEditMode ? context.colors.success : context.colors.ink,
                                backgroundColor: _isEditMode ? context.colors.success.withValues(alpha: 0.12) : Colors.transparent,
                                side: BorderSide(color: _isEditMode ? context.colors.success : context.colors.strokeLight),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                padding: EdgeInsets.symmetric(vertical: 10),
                                textStyle: NezTextStyle.eyebrow(color: context.colors.ink, fontSize: 10).copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 16),

                    // 3. Edit Mode Notice Banner (if active)
                    if (_isEditMode)
                      Container(
                        width: double.infinity,
                        margin: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        padding: EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: context.colors.success.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: context.colors.success.withValues(alpha: 0.4)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '✏️ EDIT MODE',
                              style: NezTextStyle.eyebrow(color: context.colors.success, fontSize: 10).copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Row(
                              children: [
                                GestureDetector(
                                  onTap: () {
                                    ref.read(dashboardWidgetProvider.notifier).clearWidgets();
                                    setState(() => _isEditMode = false);
                                  },
                                  child: Text(
                                    'RESET',
                                    style: NezTextStyle.eyebrow(color: context.colors.error, fontSize: 10).copyWith(
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                                SizedBox(width: 16),
                                GestureDetector(
                                  onTap: () => setState(() => _isEditMode = false),
                                  child: Text(
                                    'DONE',
                                    style: NezTextStyle.eyebrow(color: context.colors.success, fontSize: 10).copyWith(
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                    SizedBox(height: 8),

                    // 4. Dynamic Dashboard Widget List (Reorderable in Edit Mode)
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: _isEditMode
                          ? ReorderableListView(
                              shrinkWrap: true,
                              physics: NeverScrollableScrollPhysics(),
                              onReorder: (oldIndex, newIndex) {
                                ref.read(dashboardWidgetProvider.notifier).reorderWidgets(oldIndex, newIndex);
                              },
                              buildDefaultDragHandles: false,
                              children: activeWidgets.asMap().entries.map((entry) {
                                final index = entry.key;
                                final w = entry.value;
                                return Container(
                                  key: ValueKey(w.id),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      if (_isEditMode)
                                        ReorderableDragStartListener(
                                          index: index,
                                          child: Container(
                                            padding: EdgeInsets.only(top: 24, right: 12, left: 4),
                                            color: Colors.transparent,
                                            child: Icon(Icons.drag_indicator_rounded, color: context.colors.muted, size: 24),
                                          ),
                                        ),
                                      Expanded(
                                        child: _buildWidgetInstance(w, edition, widgetsContent),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                            )
                          : Column(
                              children: activeWidgets.asMap().entries.map((entry) {
                                final index = entry.key;
                                final w = entry.value;
                                return NezStaggeredListItem(
                                  index: index,
                                  child: _buildWidgetInstance(w, edition, widgetsContent),
                                );
                              }).toList(),
                            ),
                    ),

                    // Empty Dashboard State
                    if (activeWidgets.isEmpty) ...[
                      if (_isPersonalizing)
                        Container(
                          width: double.infinity,
                          margin: EdgeInsets.symmetric(horizontal: 16),
                          padding: EdgeInsets.symmetric(vertical: 48, horizontal: 24),
                          decoration: BoxDecoration(
                            color: context.colors.card,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(color: context.colors.strokeLight),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Personalizing your dashboard...',
                                style: NezTextStyle.displayLarge(fontSize: 18),
                                textAlign: TextAlign.center,
                              ),
                              SizedBox(height: 8),
                              Text(
                                'Curating your unique Nez Daily edition.',
                                style: NezTextStyle.bodySmall(color: context.colors.muted, fontSize: 14),
                                textAlign: TextAlign.center,
                              ),
                              SizedBox(height: 32),
                              // Shimmer instead of CircularProgressIndicator
                              NezShimmer(
                                child: Column(
                                  children: [
                                    NezShimmerBlock(width: double.infinity, height: 60, borderRadius: 16),
                                    SizedBox(height: 12),
                                    NezShimmerBlock(width: double.infinity, height: 80, borderRadius: 16),
                                    SizedBox(height: 12),
                                    NezShimmerBlock(width: double.infinity, height: 60, borderRadius: 16),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        Container(
                          width: double.infinity,
                          margin: EdgeInsets.symmetric(horizontal: 16),
                          padding: EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: Colors.transparent,
                          ),
                          child: Column(
                            children: [
                              Text('👋', style: TextStyle(fontSize: 48)),
                              SizedBox(height: 16),
                              Text(
                                'Welcome to Nez Daily',
                                style: NezTextStyle.displayLarge(fontSize: 22, color: context.colors.lavenderDark),
                              ),
                              SizedBox(height: 8),
                              Text(
                                'Personalize your personal information hub.',
                                style: NezTextStyle.body(color: context.colors.ink, fontSize: 14),
                                textAlign: TextAlign.center,
                              ),
                              SizedBox(height: 24),
                              ...DashboardTemplate.templates.map((template) {
                                final activeTypes = activeWidgets.map((w) => w.type).toSet();
                                final templateTypes = template.widgetTypes.toSet();
                                final isApplied = activeTypes.length == templateTypes.length && activeTypes.containsAll(templateTypes);
                                
                                return GestureDetector(
                                  onTap: isApplied ? null : () => _applyTemplateWithAnimation(template),
                                  child: Container(
                                    margin: EdgeInsets.only(bottom: 12),
                                    padding: EdgeInsets.all(16),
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
                                            color: context.colors.coral.withValues(alpha: 0.12),
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          child: Text(template.iconEmoji, style: TextStyle(fontSize: 22)),
                                        ),
                                        SizedBox(width: 16),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(template.title, style: NezTextStyle.displayLarge(fontSize: 16)),
                                              SizedBox(height: 2),
                                              Text(template.subtitle, style: NezTextStyle.bodySmall(color: context.colors.muted, fontSize: 12)),
                                            ],
                                          ),
                                        ),
                                        if (isApplied)
                                          Container(
                                            padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: context.colors.success.withValues(alpha: 0.12),
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            child: Text('APPLIED', style: NezTextStyle.eyebrow(color: context.colors.success, fontSize: 10).copyWith(fontWeight: FontWeight.bold)),
                                          )
                                        else
                                          Icon(Icons.chevron_right_rounded, color: context.colors.muted, size: 20),
                                      ],
                                    ),
                                  ),
                                );
                              }),
                              SizedBox(height: 8),
                              ElevatedButton.icon(
                                onPressed: () => showWidgetGallerySheet(context),
                                icon: Icon(Icons.add_rounded, size: 16),
                                label: Text('BUILD FROM SCRATCH'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: context.colors.ink,
                                  foregroundColor: Colors.white,
                                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      SizedBox(height: 24),
                    ],

                    SizedBox(height: 32),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
