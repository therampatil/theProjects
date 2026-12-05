import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nez_app/core/theme/theme_provider.dart';
import 'package:nez_app/features/feed/data/feed_provider.dart';
import 'package:nez_app/features/feed/presentation/new_home_screen.dart';
import 'package:nez_app/features/game/data/fake_news_game_model.dart';
import 'package:nez_app/features/game/data/fake_news_game_provider.dart';
import 'package:nez_app/features/game/presentation/fake_news_game_screen.dart';

void main() {
  group('Fake News Game - Model Tests', () {
    test('GameCard parses correctly from json', () {
      final json = {
        'id': 42,
        'headline': 'ISRO lands rover on Mars',
        'is_real': false,
        'category': 'Space',
        'source': 'Nez AI',
        'explanation': 'Not yet achieved!',
      };

      final card = GameCard.fromJson(json);
      expect(card.id, 42);
      expect(card.headline, 'ISRO lands rover on Mars');
      expect(card.isReal, isFalse);
      expect(card.category, 'Space');
      expect(card.source, 'Nez AI');
      expect(card.explanation, 'Not yet achieved!');
    });

    test('CardResult calculates isCorrect correctly', () {
      const realCard = GameCard(
        id: 1,
        headline: 'Real news headline',
        isReal: true,
        category: 'General',
        source: 'BBC',
        explanation: 'Verified',
      );
      const fakeCard = GameCard(
        id: 2,
        headline: 'Fake news headline',
        isReal: false,
        category: 'General',
        source: 'Nez AI',
        explanation: 'Fictional',
      );

      final r1 = CardResult(card: realCard, userAnsweredReal: true);
      expect(r1.isCorrect, isTrue);

      final r2 = CardResult(card: realCard, userAnsweredReal: false);
      expect(r2.isCorrect, isFalse);

      final r3 = CardResult(card: fakeCard, userAnsweredReal: false);
      expect(r3.isCorrect, isTrue);

      final r4 = CardResult(card: fakeCard, userAnsweredReal: true);
      expect(r4.isCorrect, isFalse);
    });

    test('GameResult score and grade calculation', () {
      const card = GameCard(
        id: 1,
        headline: 'Headline',
        isReal: true,
        category: 'Tech',
        source: 'Source',
        explanation: 'Exp',
      );

      final perfectResult = GameResult(
        cards: [card, card, card, card, card],
        results: List.generate(
          5,
          (_) => const CardResult(card: card, userAnsweredReal: true),
        ),
        completedAt: DateTime.now(),
      );

      expect(perfectResult.score, 5);
      expect(perfectResult.total, 5);
      expect(perfectResult.grade, contains('Perfect Detective'));
      expect(perfectResult.gradeEmoji, '🏆');
    });
  });

  group('Fake News Game - UI Tests', () {
    testWidgets('NewHomeScreen displays Real or Fake banner at bottom',
        (WidgetTester tester) async {
      final sampleArticle = ApiArticle(
        id: 1,
        title: 'Tech Breakthrough Headline',
        category: 'Technology',
      );

      final container = ProviderContainer(
        overrides: [
          homeScreenProvider.overrideWith((ref) => Future.value(HomeScreenData(
                headlines: [sampleArticle],
              ))),
          maharashtraHeadlinesProvider
              .overrideWith((ref) => Future.value([sampleArticle])),
        ],
      );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: nezDarkTheme,
            home: const NewHomeScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Find the game banner
      final gameBanner =
          find.byKey(const ValueKey('home_fake_news_game_banner'));
      expect(gameBanner, findsOneWidget);
      expect(find.text('DAILY GAME'), findsOneWidget);
      expect(find.text('Real or Fake?'), findsOneWidget);
    });

    testWidgets('FakeNewsGameScreen loads and displays card with answer buttons',
        (WidgetTester tester) async {
      const testCards = [
        GameCard(
          id: 101,
          headline: 'Major discovery announced by space agency',
          isReal: true,
          category: 'Science',
          source: 'Science Journal',
          explanation: 'It is true and confirmed.',
        ),
        GameCard(
          id: 102,
          headline: 'Government gives free cars to all citizens',
          isReal: false,
          category: 'Politics',
          source: 'Nez AI',
          explanation: 'Clearly fake.',
        ),
      ];

      final container = ProviderContainer(
        overrides: [
          fakeNewsGameProvider.overrideWith((ref) => Future.value(testCards)),
        ],
      );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: nezDarkTheme,
            home: const FakeNewsGameScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Check card headline
      expect(
          find.text('"Major discovery announced by space agency"'),
          findsOneWidget);
      expect(find.text('SCIENCE'), findsOneWidget);
      expect(find.textContaining('REAL'), findsWidgets);
      expect(find.textContaining('FAKE'), findsWidgets);
    });
  });
}
