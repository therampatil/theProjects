import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/theme/nez_colors.dart';
import '../../../../core/theme/nez_typography.dart';

class WidgetDetailModal {
  static void show({
    required BuildContext context,
    required String title,
    required String category,
    required IconData icon,
    Color? iconColor,
    required String subtitle,
    required String body,
    Map<String, String>? keyValues,
    String? actionUrl,
    String? actionLabel,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        final resolvedIconColor = iconColor ?? context.colors.coral;
        return Container(
          padding: EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: context.colors.card,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle bar
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: context.colors.strokeLight,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              SizedBox(height: 20),

              // Header Badge & Category
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: resolvedIconColor.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, size: 20, color: resolvedIconColor),
                  ),
                  SizedBox(width: 10),
                  Text(
                    category.toUpperCase(),
                    style: NezTextStyle.eyebrow(color: resolvedIconColor, fontSize: 11).copyWith(
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.1,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 14),

              // Title
              Text(
                title,
                style: NezTextStyle.displayLarge(fontSize: 18, color: context.colors.ink),
              ),
              if (subtitle.isNotEmpty) ...[
                SizedBox(height: 6),
                Text(
                  subtitle,
                  style: NezTextStyle.bodySmall(fontSize: 13, color: context.colors.muted),
                ),
              ],
              SizedBox(height: 16),

              // Key Values Grid if provided
              if (keyValues != null && keyValues.isNotEmpty) ...[
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: context.colors.canvas,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: context.colors.strokeLight, width: 1),
                  ),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final isMultiColumn = keyValues.length > 2;
                      final colWidth = isMultiColumn
                          ? (constraints.maxWidth - 12) / 2
                          : (constraints.maxWidth - (keyValues.length - 1) * 12) / keyValues.length;

                      return Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: keyValues.entries.map((e) {
                          return SizedBox(
                            width: colWidth,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  e.key.toUpperCase(),
                                  style: NezTextStyle.bodySmall(
                                    fontSize: 9.5,
                                    color: context.colors.muted,
                                  ).copyWith(fontWeight: FontWeight.bold),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                SizedBox(height: 4),
                                Text(
                                  e.value,
                                  style: NezTextStyle.displayLarge(
                                    fontSize: 13.5,
                                    color: context.colors.ink,
                                  ).copyWith(fontWeight: FontWeight.bold),
                                  softWrap: true,
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),
                ),
                SizedBox(height: 16),
              ],

              // Body content
              if (body.isNotEmpty) ...[
                Text(
                  body,
                  style: NezTextStyle.body(fontSize: 14.5, color: context.colors.ink).copyWith(height: 1.6),
                ),
                SizedBox(height: 24),
              ],

              // Action buttons (Share / Read More)
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Share.share('$title\n\n$body\n\nVia Nez Daily App');
                      },
                      icon: Icon(Icons.share_rounded, size: 16, color: context.colors.ink),
                      label: Text('Share', style: NezTextStyle.bodySmall(color: context.colors.ink)),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: context.colors.strokeLight),
                        padding: EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                  if (actionUrl != null && actionUrl.isNotEmpty) ...[
                    SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () async {
                          final uri = Uri.parse(actionUrl);
                          if (await canLaunchUrl(uri)) {
                            await launchUrl(uri, mode: LaunchMode.externalApplication);
                          }
                        },
                        icon: Icon(Icons.open_in_new_rounded, size: 16, color: Colors.white),
                        label: Text(actionLabel ?? 'Open Link', style: TextStyle(color: Colors.white)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: context.colors.coral,
                          padding: EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              SizedBox(height: 10),
            ],
          ),
        );
      },
    );
  }
}
