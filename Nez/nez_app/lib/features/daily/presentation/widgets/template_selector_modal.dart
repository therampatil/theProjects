import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/nez_colors.dart';
import '../../../../core/theme/nez_typography.dart';
import '../../data/daily_templates.dart';
import '../../data/daily_widget_provider.dart';

void showTemplateSelectorModal(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => TemplateSelectorModal(),
  );
}

class TemplateSelectorModal extends ConsumerWidget {
  const TemplateSelectorModal({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.65,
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

          // Title
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'QUICK DASHBOARD TEMPLATES',
                      style: NezTextStyle.eyebrow(color: context.colors.coral, fontSize: 10).copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Choose Your Persona Profile',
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

          SizedBox(height: 12),
          Divider(height: 1, color: context.colors.strokeLight),

          // Templates List
          Expanded(
            child: ListView.separated(
              padding: EdgeInsets.all(16),
              itemCount: DashboardTemplate.templates.length,
              separatorBuilder: (_, _) => SizedBox(height: 10),
              itemBuilder: (context, index) {
                final template = DashboardTemplate.templates[index];
                final activeWidgets = ref.watch(dashboardWidgetProvider);
                final activeTypes = activeWidgets.map((w) => w.type).toSet();
                final templateTypes = template.widgetTypes.toSet();
                final isApplied = activeTypes.length == templateTypes.length && activeTypes.containsAll(templateTypes);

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
                          color: context.colors.coral.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(template.iconEmoji, style: TextStyle(fontSize: 22)),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(template.title, style: NezTextStyle.displayLarge(fontSize: 15, color: context.colors.ink)),
                            SizedBox(height: 2),
                            Text(template.subtitle, style: NezTextStyle.bodySmall(color: context.colors.muted, fontSize: 12)),
                          ],
                        ),
                      ),
                      SizedBox(width: 10),
                      ElevatedButton(
                        onPressed: isApplied ? null : () {
                          ref.read(dashboardWidgetProvider.notifier).applyTemplate(template);
                          Navigator.of(context).pop();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Applied ${template.title} template layout!'),
                              backgroundColor: context.colors.ink,
                              duration: const Duration(seconds: 2),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isApplied ? context.colors.canvas : context.colors.coral,
                          foregroundColor: isApplied ? context.colors.ink : Colors.white,
                          elevation: 0,
                          padding: EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                            side: isApplied ? BorderSide(color: context.colors.strokeLight) : BorderSide.none,
                          ),
                        ),
                        child: Text(
                          isApplied ? 'APPLIED ✓' : 'APPLY',
                          style: NezTextStyle.eyebrow(
                            color: isApplied ? context.colors.ink : Colors.white,
                            fontSize: 10,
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
