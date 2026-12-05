import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/nez_colors.dart';
import '../../../../core/theme/nez_typography.dart';
import '../../../auth/data/auth_provider.dart';

const List<String> _dailyGreetings = [
  "Ready to discover something new today?",
  "What's on your mind today?",
  "Let's dive into some fresh insights.",
  "Your daily dose of inspiration is here.",
  "Here's what you might have missed.",
  "Stay curious and keep exploring.",
  "Take a moment to catch up.",
  "Let's make today a great day.",
  "Expand your perspective today.",
  "Your personalized feed awaits.",
  "Explore topics tailored just for you.",
  "What will you learn today?",
  "A great day to discover new ideas.",
  "Uncover the stories that matter to you.",
  "Here are some handpicked insights.",
  "Stay ahead with today's top stories.",
  "Time to explore your interests.",
  "Let's see what's trending in your world.",
  "Feed your curiosity today.",
  "Insights crafted for your daily routine.",
  "Discover new angles on your favorite topics.",
  "Empower your day with fresh knowledge.",
  "Let's fuel your intellect today.",
  "A perfect time to read something new.",
  "Your curated insights are ready.",
  "Delve into today's most interesting ideas.",
  "Keep your mind sharp with these reads.",
  "Every day is a chance to learn more.",
  "Your gateway to new perspectives.",
  "Let's wrap up your day with good reads.",
];

class InsightsGreeting extends ConsumerWidget {
  const InsightsGreeting({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final displayName = (authState.username?.isNotEmpty == true)
        ? authState.username!
        : (authState.email?.split('@').first ?? 'User');
    final firstName = displayName.split(' ').first;

    final hour = DateTime.now().hour;
    String timeGreeting;
    if (hour < 12) {
      timeGreeting = 'Good morning';
    } else if (hour < 17) {
      timeGreeting = 'Good afternoon';
    } else {
      timeGreeting = 'Good evening';
    }

    final dayOfMonth = DateTime.now().day;
    final dailyMessage = _dailyGreetings[dayOfMonth % _dailyGreetings.length];

    return Padding(
      padding: EdgeInsets.only(top: 8.0, bottom: 4.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$timeGreeting, $firstName.',
            style: NezTextStyle.displayLarge(
              fontSize: 20,
            ),
          ),
          SizedBox(height: 4),
          Text(
            dailyMessage,
            style: NezTextStyle.body(
              color: context.colors.muted,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}
