import 'package:flutter/material.dart';
import 'daily_widget_models.dart';

class DashboardTemplate {
  final String id;
  final String title;
  final String subtitle;
  final String iconEmoji;
  final IconData icon;
  final List<WidgetType> widgetTypes;

  const DashboardTemplate({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.iconEmoji,
    required this.icon,
    required this.widgetTypes,
  });

  static const List<DashboardTemplate> templates = [
    DashboardTemplate(
      id: 'general_reader',
      title: 'General Reader',
      subtitle: 'Headlines, Weather, Quotes & Sports',
      iconEmoji: '📰',
      icon: Icons.newspaper_rounded,
      widgetTypes: [
        WidgetType.weather,
        WidgetType.quote,
                WidgetType.sportsCricket,
        WidgetType.learnToday,
      ],
    ),
    DashboardTemplate(
      id: 'student_aspirant',
      title: 'Student / UPSC Aspirant',
      subtitle: 'Current Affairs, Exam Prep & Science Facts',
      iconEmoji: '🎓',
      icon: Icons.school_rounded,
      widgetTypes: [
        WidgetType.quote,
        WidgetType.currentAffairs,
        WidgetType.learnToday,
                WidgetType.jobAlerts,
      ],
    ),
    DashboardTemplate(
      id: 'software_engineer',
      title: 'Software Engineer',
      subtitle: 'AI, Tech, Startups & Career Tips',
      iconEmoji: '💻',
      icon: Icons.code_rounded,
      widgetTypes: [
                WidgetType.startups,
        WidgetType.jobAlerts,
        WidgetType.learnToday,
        WidgetType.weather,
      ],
    ),
    DashboardTemplate(
      id: 'investor_trader',
      title: 'Investor & Trader',
      subtitle: 'Stock Market, Gold/Silver & Business News',
      iconEmoji: '📈',
      icon: Icons.trending_up_rounded,
      widgetTypes: [
        WidgetType.stockMarket,
                WidgetType.startups,
        WidgetType.weather,
      ],
    ),
    DashboardTemplate(
      id: 'startup_founder',
      title: 'Startup Founder',
      subtitle: 'Funding Deals, AI News & Tech Trends',
      iconEmoji: '🚀',
      icon: Icons.rocket_launch_rounded,
      widgetTypes: [
        WidgetType.startups,
                WidgetType.stockMarket,
        WidgetType.quote,
      ],
    ),
  ];
}
