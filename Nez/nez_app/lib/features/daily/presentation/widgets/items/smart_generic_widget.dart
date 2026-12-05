import 'package:flutter/material.dart';
import '../../../../../core/theme/nez_colors.dart';
import '../../../../../core/theme/nez_typography.dart';
import '../../../data/daily_widget_models.dart';
import '../widget_detail_modal.dart';

class SmartGenericWidget extends StatelessWidget {
  final DashboardWidget widgetData;
  final Map<String, dynamic>? widgetsContent;
  final VoidCallback? onDelete;

  const SmartGenericWidget({
    super.key,
    required this.widgetData,
    this.widgetsContent,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final meta = WidgetMeta.find(widgetData.type);

    return Container(
      margin: EdgeInsets.only(bottom: 14),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.colors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: context.colors.strokeLight, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Icon(meta.icon, size: 18, color: context.colors.coral),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        meta.title.toUpperCase(),
                        style: NezTextStyle.eyebrow(color: context.colors.ink, fontSize: 10).copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                  ],
                ),
              ),
              if (onDelete != null)
                GestureDetector(
                  onTap: onDelete,
                  child: Icon(Icons.close_rounded, size: 16, color: context.colors.muted),
                ),
            ],
          ),
          SizedBox(height: 10),
          InkWell(
            onTap: () {
              WidgetDetailModal.show(
                context: context,
                title: meta.title,
                category: meta.category.name.toUpperCase(),
                icon: meta.icon,
                iconColor: context.colors.coral,
                subtitle: meta.description,
                body: 'Detailed updates and AI summaries for ${meta.title}. Custom widget design active.',
              );
            },
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: context.colors.canvas,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(meta.icon, size: 24, color: context.colors.coral.withValues(alpha: 0.8)),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(meta.title, style: NezTextStyle.displayLarge(fontSize: 13.5)),
                        SizedBox(height: 2),
                        Text(meta.description, style: NezTextStyle.bodySmall(fontSize: 11, color: context.colors.muted)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
