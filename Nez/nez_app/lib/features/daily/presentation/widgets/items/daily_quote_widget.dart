import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../../core/theme/nez_colors.dart';
import '../../../../../core/theme/nez_typography.dart';
import '../../../data/daily_widget_models.dart';
import '../widget_detail_modal.dart';

class DailyQuoteWidget extends StatelessWidget {
  final DashboardWidget widgetData;
  final Map<String, dynamic>? widgetsContent;
  final VoidCallback? onDelete;

  const DailyQuoteWidget({
    super.key,
    required this.widgetData,
    this.widgetsContent,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isWishes = widgetData.type == WidgetType.wishes;

    final String headerTitle;
    final IconData headerIcon;
    final String mainText;
    final String subText;
    final String shareText;
    final String modalCategory;
    final String modalBodyText;

    if (isWishes) {
      final hour = DateTime.now().hour;
      final String timeGreeting;
      final String timeDefaultMsg;

      if (hour >= 5 && hour < 12) {
        headerTitle = 'MORNING WISHES & GREETINGS';
        headerIcon = Icons.wb_sunny_rounded;
        timeGreeting = 'Good Morning! ☀️';
        timeDefaultMsg = 'Have an inspiring, productive, and focused day ahead.';
        modalBodyText = 'Start your morning with clarity, positive energy, and purposeful drive.';
      } else if (hour >= 12 && hour < 17) {
        headerTitle = 'AFTERNOON WISHES & GREETINGS';
        headerIcon = Icons.light_mode_rounded;
        timeGreeting = 'Good Afternoon! 🌤️';
        timeDefaultMsg = 'Keep up the momentum and power through your midday goals.';
        modalBodyText = 'Recharge your focus and keep moving forward with confidence this afternoon.';
      } else if (hour >= 17 && hour < 21) {
        headerTitle = 'EVENING WISHES & GREETINGS';
        headerIcon = Icons.wb_twilight_rounded;
        timeGreeting = 'Good Evening! 🌇';
        timeDefaultMsg = 'Unwind, reflect on your accomplishments, and enjoy a peaceful evening.';
        modalBodyText = 'Take a breath, celebrate today\'s progress, and relax your mind.';
      } else {
        headerTitle = 'NIGHT WISHES & THOUGHTS';
        headerIcon = Icons.bedtime_rounded;
        timeGreeting = 'Good Night & Rest Well! 🌙';
        timeDefaultMsg = 'Rest deeply, recharge your energy, and dream big for tomorrow.';
        modalBodyText = 'End your day on a peaceful note, recharge deeply, and wake up refreshed.';
      }

      final wishesData = widgetsContent?['wishes'] as Map<String, dynamic>?;
      final greeting = wishesData?['greeting'] ?? timeGreeting;
      final message = wishesData?['message'] ?? timeDefaultMsg;
      mainText = greeting;
      subText = message;
      shareText = '$greeting\n\n$message\n\nVia Nez Daily App';
      modalCategory = headerTitle;
    } else {
      headerTitle = 'DAILY SPARK & QUOTE';
      headerIcon = Icons.format_quote_rounded;
      final quoteData = widgetsContent?['quote'] as Map<String, dynamic>?;
      final quote = quoteData?['quote'] ?? 'The secret of getting ahead is getting started.';
      final author = quoteData?['author'] ?? 'Mark Twain';
      mainText = '"$quote"';
      subText = '— $author';
      shareText = '"$quote"\n— $author\n\nVia Nez Daily App';
      modalCategory = 'Daily Spark & Quote';
      modalBodyText = 'Daily inspirational thought to fuel your focus, ambition, and productivity for the day ahead.';
    }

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
                    Icon(headerIcon, size: 18, color: context.colors.coral),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        headerTitle,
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
              const SizedBox(width: 8),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: Icon(Icons.share_rounded, size: 16, color: context.colors.muted),
                    onPressed: () {
                      Share.share(shareText);
                    },
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                  const SizedBox(width: 10),
                  if (onDelete != null)
                    GestureDetector(
                      onTap: onDelete,
                      child: Icon(Icons.close_rounded, size: 16, color: context.colors.muted),
                    ),
                ],
              ),
            ],
          ),
          SizedBox(height: 10),
          InkWell(
            onTap: () {
              WidgetDetailModal.show(
                context: context,
                title: mainText,
                category: modalCategory,
                icon: headerIcon,
                iconColor: context.colors.coral,
                subtitle: subText,
                body: modalBodyText,
              );
            },
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: context.colors.canvas,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    mainText,
                    style: NezTextStyle.body(fontSize: 13.5, color: context.colors.ink).copyWith(
                      fontStyle: isWishes ? FontStyle.normal : FontStyle.italic,
                      fontWeight: isWishes ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    subText,
                    style: NezTextStyle.bodySmall(
                      fontSize: 11.5,
                      color: isWishes ? context.colors.ink : context.colors.coral,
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
