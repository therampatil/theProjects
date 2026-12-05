import 'package:flutter/material.dart';

import '../../../../core/theme/nez_colors.dart';
import '../../../../core/theme/nez_typography.dart';

class ProfileStreakMiniCard extends StatelessWidget {
  const ProfileStreakMiniCard({required this.data, super.key});

  final dynamic data;

  @override
  Widget build(BuildContext context) {
    final streak = data.currentStreak as int;
    final total = data.totalArticlesRead as int;
    final longest = data.longestStreak as int;

    String streakMsg;
    if (streak == 0) {
      streakMsg = 'No active streak — open an article to start one!';
    } else if (streak < 3) {
      streakMsg = 'Great start! Keep reading daily to build your streak.';
    } else if (streak < 7) {
      streakMsg = "You're on a roll! $streak days and counting.";
    } else {
      streakMsg = "Incredible! $streak-day streak — you're unstoppable.";
    }

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.colors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: context.colors.strokeLight, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: context.colors.ink.withValues(alpha: 0.06),
            blurRadius: 14,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '$streak',
                style: NezTextStyle.displayLarge(fontSize: 48),
              ),
              SizedBox(width: 8),
              Padding(
                padding: EdgeInsets.only(bottom: 6),
                child: Text(
                  'day streak',
                  style: NezTextStyle.subtitle(fontSize: 16),
                ),
              ),
              Spacer(),
              // Streak flame indicator
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: streak > 0
                      ? context.colors.coral.withValues(alpha: 0.12)
                      : context.colors.card,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: streak > 0
                        ? context.colors.coral.withValues(alpha: 0.5)
                        : context.colors.strokeLight,
                    width: 1.5,
                  ),
                ),
                child: Text(
                  streak > 0 ? '🔥 Active' : 'Start now',
                  style: NezTextStyle.chipLabel(
                    fontSize: 10,
                    color: streak > 0 ? context.colors.coralDark : context.colors.muted,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 6),
          Text(streakMsg, style: NezTextStyle.subtitle(fontSize: 13)),
          SizedBox(height: 16),
          Container(
            height: 1,
            color: context.colors.strokeLight,
          ),
          SizedBox(height: 14),
          Row(
            children: [
              Expanded(child: _MiniStat(label: 'Articles Read', value: '$total')),
              Container(
                width: 1.5,
                height: 36,
                color: context.colors.strokeLight,
              ),
              Expanded(
                child:
                    _MiniStat(label: 'Longest Streak', value: '$longest days'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: NezTextStyle.displayLarge(fontSize: 20)),
          Text(label, style: NezTextStyle.subtitle(fontSize: 11)),
        ],
      ),
    );
  }
}

const Map<String, String> _kCategoryEmoji = {
  'Technology': '💻',
  'Business': '📊',
  'Laws': '⚖️',
  'Society': '🌐',
  'Global': '🗺️',
  'Money': '💰',
  'Environment': '🌿',
  'Career': '📈',
  'Social': '💬',
  'Education': '🎓',
};

class ProfilePreferenceChip extends StatelessWidget {
  const ProfilePreferenceChip({required this.label, super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        color: context.colors.yellow,
        borderRadius: BorderRadius.circular(40),
        border: Border.all(color: context.colors.strokeInk, width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            _kCategoryEmoji[label] ?? '•',
            style: TextStyle(fontSize: 12),
          ),
          SizedBox(width: 6),
          Text(
            label.toUpperCase(),
            style: NezTextStyle.chipLabel(fontSize: 10, color: Colors.black87),
          ),
        ],
      ),
    );
  }
}
