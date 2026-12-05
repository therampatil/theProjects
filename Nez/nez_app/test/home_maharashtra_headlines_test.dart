import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nez_app/core/theme/theme_provider.dart';
import 'package:nez_app/features/feed/data/feed_provider.dart';
import 'package:nez_app/features/feed/presentation/new_home_screen.dart';

void main() {
  group('Maharashtra Headlines Tests', () {
    test('ApiArticle fromHeadlineJson parses category and language correctly', () {
      final json = {
        'id': 101,
        'headline': 'राज ठाकरे यांची मुंबईत मोठी सभा',
        'article_url': 'https://example.com/mh1',
        'source': 'Maharashtra Times',
        'category': 'Maharashtra',
        'language': 'mr',
        'overview': 'मुंबईत झालेल्या सभेत राज ठाकरे यांनी भूमिका मांडली.',
      };

      final article = ApiArticle.fromHeadlineJson(json);
      expect(article.id, 101);
      expect(article.title, 'राज ठाकरे यांची मुंबईत मोठी सभा');
      expect(article.category, 'Maharashtra');
      expect(article.language, 'mr');
    });

    testWidgets('NewHomeScreen displays Maharashtra shift button and toggles', (tester) async {
      final sampleArticle = ApiArticle(
        id: 1,
        title: 'Tech giant announces new breakthrough',
        category: 'Technology',
      );
      final sampleMhArticle = ApiArticle(
        id: 2,
        title: 'महाराष्ट्रात नव्या धोरणाची घोषणा',
        category: 'Maharashtra',
        language: 'mr',
      );

      final container = ProviderContainer(
        overrides: [
          homeScreenProvider.overrideWith((ref) => Future.value(HomeScreenData(
                headlines: [sampleArticle],
              ))),
          maharashtraHeadlinesProvider.overrideWith((ref) => Future.value([sampleMhArticle])),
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

      // Find the Maharashtra shift button
      final shiftButton = find.byKey(const ValueKey('maharashtra_shift_button'));
      expect(shiftButton, findsOneWidget);

      // Verify initial state shows Top Headlines
      expect(find.text('TOP HEADLINES'), findsNothing); // label is 'The Daily 12' -> displayed as Top Headlines
      expect(find.text('Top Headlines'), findsOneWidget);

      // Tap the shift button to switch to Maharashtra headlines
      await tester.tap(shiftButton);
      await tester.pumpAndSettle();

      // Maharashtra card is displayed
      expect(find.text('महाराष्ट्रात नव्या धोरणाची घोषणा'), findsOneWidget);
      // Maharashtra card badge is displayed while section header title remains consistent
      expect(find.text('MAHARASHTRA'), findsOneWidget);

      // Tap again to shift back to Top Headlines
      await tester.tap(shiftButton);
      await tester.pumpAndSettle();

      // Original top headlines are displayed again
      expect(find.text('Top Headlines'), findsOneWidget);
      expect(find.text('Tech giant announces new breakthrough'), findsOneWidget);
    });
  });
}
