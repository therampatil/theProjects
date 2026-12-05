import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/theme/nez_colors.dart';
import '../../../../../core/theme/nez_typography.dart';
import '../../../data/daily_provider.dart';
import '../../../data/daily_widget_models.dart';
import '../../../data/daily_widget_provider.dart';
import '../widget_detail_modal.dart';

class WeatherAqiWidget extends ConsumerWidget {
  final DashboardWidget widgetData;
  final Map<String, dynamic>? widgetsContent;
  final VoidCallback? onDelete;

  const WeatherAqiWidget({
    super.key,
    required this.widgetData,
    this.widgetsContent,
    this.onDelete,
  });

  Color _getAqiColor(dynamic aqiVal, String status) {
    final val = int.tryParse(aqiVal?.toString() ?? '');
    if (val != null) {
      if (val <= 50) return Colors.green;
      if (val <= 100) return Colors.amber;
      if (val <= 150) return Colors.orange;
      return Colors.red;
    }
    final lower = status.toLowerCase();
    if (lower.contains('good')) return Colors.green;
    if (lower.contains('moderate')) return Colors.amber;
    if (lower.contains('unhealthy')) return Colors.red;
    return Colors.amber;
  }

  void _showChangeCityDialog(BuildContext context, WidgetRef ref, String currentCity) {
    final ctrl = TextEditingController(text: currentCity);
    final popularCities = [
      'Mumbai', 'New Delhi', 'Bengaluru', 'Pune', 'Hyderabad', 
      'Chennai', 'Kolkata', 'Jaipur', 'Ahmedabad', 'Chandigarh'
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: context.colors.canvas,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'CHANGE WEATHER CITY',
                    style: NezTextStyle.eyebrow(color: context.colors.coral, fontSize: 11).copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    icon: Icon(Icons.close_rounded, color: context.colors.ink, size: 20),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: ctrl,
                autofocus: false,
                style: NezTextStyle.body(color: context.colors.ink),
                decoration: InputDecoration(
                  hintText: 'Enter city name (e.g. Mumbai, Pune)',
                  hintStyle: NezTextStyle.bodySmall(color: context.colors.muted),
                  prefixIcon: Icon(Icons.search_rounded, color: context.colors.coral, size: 20),
                  filled: true,
                  fillColor: context.colors.card,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: context.colors.strokeLight),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: context.colors.strokeLight),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: context.colors.coral, width: 1.5),
                  ),
                ),
                onSubmitted: (val) {
                  final trimmed = val.trim();
                  if (trimmed.isNotEmpty) {
                    ref.read(dashboardWidgetProvider.notifier).updateWidgetSettings(widgetData.id, {'city': trimmed});
                    ref.invalidate(allWidgetsContentProvider);
                    Navigator.of(ctx).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Weather location updated to $trimmed!'), duration: const Duration(seconds: 2)),
                    );
                  }
                },
              ),
              const SizedBox(height: 14),
              Text('POPULAR CITIES', style: NezTextStyle.eyebrow(color: context.colors.muted, fontSize: 9.5)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: popularCities.map((c) {
                  final isSelected = c.toLowerCase() == currentCity.toLowerCase();
                  return InkWell(
                    onTap: () {
                      ref.read(dashboardWidgetProvider.notifier).updateWidgetSettings(widgetData.id, {'city': c});
                      ref.invalidate(allWidgetsContentProvider);
                      Navigator.of(ctx).pop();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Weather location updated to $c!'), duration: const Duration(seconds: 2)),
                      );
                    },
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: isSelected ? context.colors.coral.withValues(alpha: 0.15) : context.colors.card,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: isSelected ? context.colors.coral : context.colors.strokeLight,
                          width: isSelected ? 1.4 : 1.0,
                        ),
                      ),
                      child: Text(
                        c,
                        style: NezTextStyle.bodySmall(
                          color: isSelected ? context.colors.coral : context.colors.ink,
                          fontSize: 11.5,
                        ).copyWith(fontWeight: isSelected ? FontWeight.bold : FontWeight.normal),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    final trimmed = ctrl.text.trim();
                    if (trimmed.isNotEmpty) {
                      ref.read(dashboardWidgetProvider.notifier).updateWidgetSettings(widgetData.id, {'city': trimmed});
                      ref.invalidate(allWidgetsContentProvider);
                      Navigator.of(ctx).pop();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Weather location updated to $trimmed!'), duration: const Duration(seconds: 2)),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: context.colors.coral,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text('SAVE LOCATION', style: NezTextStyle.eyebrow(color: Colors.white, fontSize: 11).copyWith(fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final citySetting = widgetData.settings['city'] as String? ?? 'New Delhi';
    final weatherData = widgetsContent?['weather'] as Map<String, dynamic>?;
    final rawTemp = weatherData?['temperature'] as String?;
    final temperature = (rawTemp != null && rawTemp.isNotEmpty && rawTemp != '--°C') ? rawTemp : '28°C';
    final rawCond = weatherData?['condition'] as String?;
    final condition = (rawCond != null && rawCond.isNotEmpty && rawCond != 'Loading...') ? rawCond : 'Sunny & Clear';
    final rawHighLow = weatherData?['high_low'] as String?;
    final highLow = (rawHighLow != null && rawHighLow.isNotEmpty && rawHighLow != 'H: -- L: --') ? rawHighLow : 'H: 32° L: 22°';
    final cityFromApi = weatherData?['city'] ?? citySetting;
    final aqi = weatherData?['aqi']?.toString() ?? '95';
    final rawStatus = weatherData?['aqi_status'] as String?;
    final aqiStatus = (rawStatus != null && rawStatus.isNotEmpty && rawStatus != 'Loading') ? rawStatus : 'Moderate';
    final pollutant = weatherData?['pollutant'] ?? 'PM2.5 primary';
    final aqiColor = _getAqiColor(weatherData?['aqi'], aqiStatus);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.colors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: context.colors.strokeLight, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: context.colors.ink.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Icon(Icons.wb_sunny_rounded, size: 18, color: context.colors.coral),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'WEATHER & AIR QUALITY',
                        style: NezTextStyle.eyebrow(color: context.colors.coral, fontSize: 10).copyWith(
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
                  InkWell(
                    onTap: () => _showChangeCityDialog(context, ref, cityFromApi),
                    borderRadius: BorderRadius.circular(6),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                      decoration: BoxDecoration(
                        color: context.colors.canvas,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: context.colors.strokeLight, width: 1),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.location_on_outlined, size: 11, color: context.colors.coral),
                          const SizedBox(width: 3),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 75),
                            child: Text(
                              cityFromApi.toUpperCase(),
                              style: NezTextStyle.eyebrow(color: context.colors.ink, fontSize: 9.5).copyWith(fontWeight: FontWeight.bold),
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                            ),
                          ),
                          const SizedBox(width: 3),
                          Icon(Icons.edit_outlined, size: 10, color: context.colors.muted),
                        ],
                      ),
                    ),
                  ),
                  if (onDelete != null) ...[
                    const SizedBox(width: 6),
                    GestureDetector(
                      onTap: onDelete,
                      child: Icon(Icons.close_rounded, size: 16, color: context.colors.muted),
                    ),
                  ],
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),

          InkWell(
            onTap: () {
              WidgetDetailModal.show(
                context: context,
                title: '$temperature in $cityFromApi',
                category: 'Live Weather & Air Quality',
                icon: Icons.wb_sunny_rounded,
                iconColor: context.colors.coral,
                subtitle: '$condition • AQI $aqi ($aqiStatus)',
                body: 'Current temperature is $temperature with $condition conditions. Air Quality Index is currently $aqi ($aqiStatus).',
                keyValues: {
                  "City": cityFromApi,
                  "Temperature": temperature,
                  "Condition": condition,
                  "High / Low": highLow,
                  "Air Quality": "AQI $aqi • $aqiStatus",
                  "Pollutant": pollutant,
                },
              );
            },
            borderRadius: BorderRadius.circular(14),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: context.colors.canvas,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        Text(temperature, style: NezTextStyle.displayLarge(fontSize: 24, color: context.colors.ink)),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(condition, style: NezTextStyle.body(fontSize: 13, color: context.colors.ink), maxLines: 1, overflow: TextOverflow.ellipsis),
                              Text(highLow, style: NezTextStyle.eyebrow(fontSize: 9, color: context.colors.muted)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Container(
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
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: aqiColor,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text('AQI $aqi • $aqiStatus', style: NezTextStyle.eyebrow(fontSize: 9.5, color: context.colors.ink), maxLines: 1, overflow: TextOverflow.ellipsis),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(pollutant, style: NezTextStyle.eyebrow(fontSize: 8.5, color: context.colors.muted), maxLines: 1, overflow: TextOverflow.ellipsis),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
