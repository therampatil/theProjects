import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/nez_colors.dart';
import '../../../core/theme/nez_typography.dart';
import '../../../shared/services/api_client.dart';
import '../../../shared/widgets/nez_page_header.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/insights_provider.dart';
import '../data/insights_model.dart';
import 'widgets/greeting_widget.dart';

// ── Insights Screen ────────────────────────────────────────────────────────────
class InsightsScreen extends ConsumerWidget {
  const InsightsScreen({super.key});

  static const _weekDays = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final insightsAsync = ref.watch(insightsProvider);

    return Scaffold(
      backgroundColor: context.colors.canvas,
      body: SafeArea(
        child: RefreshIndicator(
          color: context.colors.coral,
          backgroundColor: context.colors.card,
          strokeWidth: 2.5,
          onRefresh: () => ref.refresh(insightsProvider.future),
          child: SingleChildScrollView(
            physics: AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            padding: EdgeInsets.only(bottom: 48),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 20),
                  NezPageHeader(
                    eyebrow: 'YOUR STATS',
                    title: 'Insights',
                  ),
                  SizedBox(height: 16),
                  InsightsGreeting(),
                  SizedBox(height: 24),
                  insightsAsync.when(
                    loading: () => const _LoadingBody(),
                    error: (e, _) => _ErrorBody(
                      message: e.toString(),
                      onRetry: () => ref.refresh(insightsProvider.future),
                    ),
                    data: (data) =>
                        _InsightsBody(data: data, weekDays: _weekDays),
                  ),
                  SizedBox(height: 32),
                  Center(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final confirm = await showDialog<bool>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            backgroundColor: context.colors.card,
                            title: Text('Reset App Data?'),
                            content: Text(
                              'This will permanently clear all your reading history, streaks, and preferences. Are you sure you want to proceed?',
                              style: TextStyle(color: context.colors.muted),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(ctx, false),
                                child: Text('Cancel', style: TextStyle(color: context.colors.ink)),
                              ),
                              TextButton(
                                onPressed: () => Navigator.pop(ctx, true),
                                child: Text('Reset Data', style: TextStyle(color: context.colors.error)),
                              ),
                            ],
                          ),
                        );

                        if (confirm != true) return;

                        try {
                          // Clear backend interactions/insights
                          final client = ref.read(apiClientProvider).client;
                          await client.post('/users/me/insights/reset');
                        } catch (_) {}

                        // Clear local state
                        final prefs = await SharedPreferences.getInstance();
                        await prefs.clear();
                        
                        // Refresh insights state
                        ref.invalidate(insightsProvider);
                        
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('App data reset.')),
                          );
                        }
                      },
                      icon: Icon(Icons.refresh_rounded, size: 18),
                      label: Text('Reset Data'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: context.colors.coral,
                        side: BorderSide(color: context.colors.coral),
                        padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ── Loading / Error ────────────────────────────────────────────────────────────

class _LoadingBody extends StatelessWidget {
  const _LoadingBody();

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 300,
        child: Center(
          child: CircularProgressIndicator(
              color: context.colors.coral, strokeWidth: 2.5),
        ),
      );
}

class _ErrorBody extends StatelessWidget {
  const _ErrorBody({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        padding: EdgeInsets.all(28),
        decoration: BoxDecoration(
          color: context.colors.card,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: context.colors.strokeLight, width: 1.5),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.bar_chart_rounded,
                size: 40, color: context.colors.muted),
            SizedBox(height: 12),
            Text('Could not load insights',
                style: NezTextStyle.displayLarge(fontSize: 20)),
            SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: NezTextStyle.subtitle(fontSize: 13),
              maxLines: 3,
            ),
            SizedBox(height: 16),
            GestureDetector(
              onTap: onRetry,
              child: Container(
                padding: EdgeInsets.symmetric(
                    horizontal: 28, vertical: 12),
                decoration: BoxDecoration(
                  color: context.colors.coral,
                  borderRadius: BorderRadius.circular(40),
                  border: Border.all(
                      color: context.colors.strokeInk, width: 1.5),
                ),
                child: Text('Retry', style: NezTextStyle.button()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Insights Body ─────────────────────────────────────────────────────────────

class _InsightsBody extends StatelessWidget {
  const _InsightsBody({required this.data, required this.weekDays});
  final InsightsData data;
  final List<String> weekDays;

  @override
  Widget build(BuildContext context) {
    final streakLabel = data.currentStreak > 0
        ? '🔥 ${data.currentStreak}-day streak · Keep it up!'
        : 'No active streak — start reading today!';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _StatsRow(data: data),
        SizedBox(height: 20),
        _SectionCard(
          title: 'Reading Streak',
          subtitle: streakLabel,
          child: _StreakCalendar(grid: data.streakGrid, weekDays: weekDays),
        ),
        SizedBox(height: 16),
        _SectionCard(
          title: 'This Week',
          subtitle: 'Articles read per day',
          child: _WeeklyBarChart(
              reads: data.weeklyReads, weekDays: weekDays),
        ),
        SizedBox(height: 16),
        if (data.topCategories.isNotEmpty) ...[
          _SectionCard(
            title: 'Top Categories',
            subtitle: "Based on articles you've read",
            child: _CategoryBreakdown(categories: data.topCategories),
          ),
          SizedBox(height: 16),
        ],
        _SectionCard(
          title: 'Time Spent Reading',
          subtitle: 'Total across all articles',
          child: _ReadingTimeRow(data: data),
        ),
      ],
    );
  }
}

// ── Stat Cards ────────────────────────────────────────────────────────────────

class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.data});
  final InsightsData data;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Expanded(
            child: _StatCard(
              value: '${data.totalArticlesRead}',
              label: 'Articles\nRead',
              accent: context.colors.lavender,
            ),
          ),
          SizedBox(width: 10),
          Expanded(
            child: _StatCard(
              value: '${data.currentStreak}',
              label: 'Day\nStreak',
              accent: context.colors.coral,
            ),
          ),
          SizedBox(width: 10),
          Expanded(
            child: _StatCard(
              value:
                  InsightsData.formatSeconds(data.thisWeekReadSeconds),
              label: 'Time\nThis Week',
              accent: context.colors.yellow,
            ),
          ),
        ],
      );
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.value,
    required this.label,
    required this.accent,
  });
  final String value;
  final String label;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 16, horizontal: 14),
      decoration: BoxDecoration(
        color: context.colors.card,
        border: Border.all(color: context.colors.strokeLight, width: 1.5),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: context.colors.ink.withValues(alpha: 0.05),
            offset: Offset(0, 4),
            blurRadius: 12,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 4,
            decoration: BoxDecoration(
              color: accent,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          SizedBox(height: 8),
          Text(value,
              style: NezTextStyle.displayLarge(fontSize: 26)),
          SizedBox(height: 4),
          Text(label, style: NezTextStyle.subtitle(fontSize: 11)),
        ],
      ),
    );
  }
}

// ── Section Card ───────────────────────────────────────────────────────────────

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.subtitle,
    required this.child,
  });
  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: context.colors.card,
        border: Border.all(color: context.colors.strokeLight, width: 1.5),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: context.colors.ink.withValues(alpha: 0.05),
            offset: Offset(0, 4),
            blurRadius: 16,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(18, 16, 18, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: NezTextStyle.displayLarge(fontSize: 18)),
                SizedBox(height: 2),
                Text(subtitle,
                    style: NezTextStyle.subtitle(fontSize: 12)),
              ],
            ),
          ),
          Container(height: 1, color: context.colors.strokeLight),
          Padding(
              padding: EdgeInsets.all(18), child: child),
        ],
      ),
    );
  }
}

// ── Streak Calendar ───────────────────────────────────────────────────────────

class _StreakCalendar extends StatelessWidget {
  const _StreakCalendar(
      {required this.grid, required this.weekDays});
  final List<bool> grid;
  final List<String> weekDays;

  @override
  Widget build(BuildContext context) {
    final cells = List<bool>.from(grid);
    while (cells.length < 35) {
      cells.insert(0, false);
    }

    final now = DateTime.now();
    final firstDayOfMonth = DateTime(now.year, now.month, 1);
    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    // Monday is 1, Sunday is 7. We want Monday=0...Sunday=6
    final offset = firstDayOfMonth.weekday - 1;
    final totalSlots = offset + daysInMonth;
    final rowsCount = (totalSlots / 7).ceil();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: weekDays
              .map(
                (d) => SizedBox(
                  width: 32,
                  child: Text(
                    d,
                    textAlign: TextAlign.center,
                    style: NezTextStyle.bodySmall(
                        color: context.colors.muted, fontSize: 12),
                  ),
                ),
              )
              .toList(),
        ),
        SizedBox(height: 12),
        ...List.generate(rowsCount, (row) {
          return Padding(
            padding: EdgeInsets.only(bottom: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(7, (col) {
                final idx = row * 7 + col;
                final bool isCurrentMonthDay =
                    idx >= offset && idx < offset + daysInMonth;

                if (!isCurrentMonthDay) {
                  return SizedBox(width: 32, height: 32);
                }

                final day = idx - offset + 1;
                final diff = now.day - day;

                bool active = false;
                if (diff >= 0) {
                  final cellIdx = cells.length - 1 - diff;
                  if (cellIdx >= 0 && cellIdx < cells.length) {
                    active = cells[cellIdx];
                  }
                }

                return AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeOutCubic,
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: active ? context.colors.lavender : context.colors.canvas,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: active
                          ? context.colors.lavenderDark.withValues(alpha: 0.5)
                          : context.colors.strokeLight.withValues(alpha: 0.6),
                      width: active ? 2.0 : 1.5,
                    ),
                    boxShadow: active
                        ? [
                            BoxShadow(
                              color: context.colors.lavenderGlow,
                              offset: Offset(0, 4),
                              blurRadius: 8,
                            )
                          ]
                        : [],
                  ),
                  child: active
                      ? Icon(Icons.local_fire_department_rounded,
                          size: 16, color: Colors.white)
                      : Center(
                          child: Text(
                            '$day',
                            style: NezTextStyle.bodySmall(
                              color: context.colors.muted.withValues(alpha: 0.5),
                              fontSize: 11,
                            ),
                          ),
                        ),
                );
              }),
            ),
          );
        }),
        SizedBox(height: 12),
        Row(
          children: [
            Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                color: context.colors.lavender,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(
                    color: context.colors.lavenderDark.withValues(alpha: 0.5),
                    width: 1.5),
                boxShadow: [
                  BoxShadow(
                    color: context.colors.lavenderGlow,
                    offset: Offset(0, 2),
                    blurRadius: 4,
                  )
                ],
              ),
              child: Icon(Icons.local_fire_department_rounded,
                  size: 10, color: Colors.white),
            ),
            SizedBox(width: 8),
            Text('Read',
                style: NezTextStyle.bodySmall(
                    color: context.colors.ink, fontSize: 12)),
            SizedBox(width: 20),
            Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                color: context.colors.canvas,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(
                    color: context.colors.strokeLight.withValues(alpha: 0.6),
                    width: 1.5),
              ),
            ),
            SizedBox(width: 8),
            Text('Missed',
                style: NezTextStyle.bodySmall(
                    color: context.colors.muted, fontSize: 12)),
          ],
        ),
      ],
    );
  }
}

// ── Weekly Bar Chart ──────────────────────────────────────────────────────────

class _WeeklyBarChart extends StatelessWidget {
  const _WeeklyBarChart(
      {required this.reads, required this.weekDays});
  final List<int> reads;
  final List<String> weekDays;

  @override
  Widget build(BuildContext context) {
    final maxVal =
        reads.fold<int>(1, (p, e) => e > p ? e : p).toDouble();
    final today = DateTime.now().weekday - 1;

    return SizedBox(
      height: 140,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(7, (i) {
          final val = i < reads.length ? reads[i] : 0;
          final pct = val / maxVal;
          final isToday = i == today;
          return Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(
                '$val',
                style: NezTextStyle.bodySmall(
                  fontSize: 11,
                  color:
                      isToday ? context.colors.ink : context.colors.muted,
                ).copyWith(
                  fontWeight: isToday
                      ? FontWeight.w900
                      : FontWeight.w400,
                ),
              ),
              SizedBox(height: 4),
              AnimatedContainer(
                duration: const Duration(milliseconds: 400),
                curve: Curves.easeOut,
                width: 28,
                height: (80 * pct).clamp(2, 80),
                decoration: BoxDecoration(
                  color: isToday
                      ? context.colors.coral
                      : context.colors.muted.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.vertical(
                      top: Radius.circular(6)),
                ),
              ),
              SizedBox(height: 6),
              Text(
                i < weekDays.length ? weekDays[i] : '',
                style: NezTextStyle.bodySmall(
                  fontSize: 11,
                  color:
                      isToday ? context.colors.ink : context.colors.muted,
                ).copyWith(
                  fontWeight: isToday
                      ? FontWeight.w900
                      : FontWeight.w400,
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}

// ── Category Breakdown ────────────────────────────────────────────────────────

class _CategoryBreakdown extends StatelessWidget {
  const _CategoryBreakdown({required this.categories});
  final List<CategoryStat> categories;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: categories.map((cat) {
        return Padding(
          padding: EdgeInsets.only(bottom: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment:
                    MainAxisAlignment.spaceBetween,
                children: [
                  Text(cat.label,
                      style: NezTextStyle.body(fontSize: 13)),
                  Text(
                    '${cat.count} · ${(cat.pct * 100).round()}%',
                    style: NezTextStyle.bodySmall(fontSize: 11),
                  ),
                ],
              ),
              SizedBox(height: 8),
              LayoutBuilder(
                builder: (_, constraints) => ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: Stack(
                    children: [
                      Container(
                        height: 8,
                        width: double.infinity,
                        color: context.colors.strokeLight,
                      ),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 500),
                        curve: Curves.easeOut,
                        height: 8,
                        width: constraints.maxWidth * cat.pct,
                        decoration: BoxDecoration(
                          color: context.colors.ink,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

// ── Reading Time Row ──────────────────────────────────────────────────────────

class _ReadingTimeRow extends StatelessWidget {
  const _ReadingTimeRow({required this.data});
  final InsightsData data;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _TimeStatBlock(
            value:
                InsightsData.formatSeconds(data.totalReadSeconds),
            label: 'Total\nAll Time',
          ),
        ),
        Container(
            width: 1.5, height: 48, color: context.colors.strokeLight),
        Expanded(
          child: _TimeStatBlock(
            value: InsightsData.formatSeconds(
                data.thisWeekReadSeconds),
            label: 'This\nWeek',
          ),
        ),
        Container(
            width: 1.5, height: 48, color: context.colors.strokeLight),
        Expanded(
          child: _TimeStatBlock(
            value:
                InsightsData.formatSeconds(data.todayReadSeconds),
            label: 'Today',
          ),
        ),
      ],
    );
  }
}

class _TimeStatBlock extends StatelessWidget {
  const _TimeStatBlock({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            value,
            style: NezTextStyle.displayLarge(fontSize: 20),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            style: NezTextStyle.subtitle(fontSize: 11),
          ),
        ],
      ),
    );
  }
}
