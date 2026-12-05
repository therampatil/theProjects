import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nez_app/core/theme/theme_provider.dart';
import 'package:nez_app/features/explore/presentation/explore_screen.dart';
import 'package:nez_app/features/feed/data/feed_provider.dart';

void main() {
  test('ApiArticle parses Maharashtra article and language correctly', () {
    final json = {
      'id': 101,
      'title': 'महाराष्ट्रातील मोठी बातमी',
      'url': 'https://example.com/mr-news',
      'source': 'ABP Majha',
      'category': 'Maharashtra',
      'language': 'mr',
      'overview': 'संक्षिप्त सारांश',
      'created_at': '2026-09-29T10:00:00Z',
    };

    final article = ApiArticle.fromJson(json);
    expect(article.id, 101);
    expect(article.title, 'महाराष्ट्रातील मोठी बातमी');
    expect(article.category, 'Maharashtra');
    expect(article.language, 'mr');
    expect(article.source, 'ABP Majha');
  });

  testWidgets('ExploreScreen displays For You and Maharashtra categories', (WidgetTester tester) async {
    final mockMaharashtraArticle = ApiArticle(
      id: 999,
      title: 'महाराष्ट्र ताज्या घडामोडी',
      source: 'TV9 Marathi',
      category: 'Maharashtra',
      language: 'mr',
      overview: 'सविस्तर बातमी',
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          maharashtraFeedProvider.overrideWith((ref) => Future.value([mockMaharashtraArticle])),
          feedProvider.overrideWith((ref) => Future.value([])),
        ],
        child: MaterialApp(
          theme: nezLightTheme,
          home: const ExploreScreen(),
        ),
      ),
    );

    // Initial pump
    await tester.pumpAndSettle();

    // Verify 'For You' and 'Maharashtra' are in the categories row
    expect(find.text('For You'), findsOneWidget);
    expect(find.text('Maharashtra'), findsOneWidget);

    // Tap on Maharashtra category
    await tester.tap(find.text('Maharashtra'));
    await tester.pumpAndSettle();

    // Verify Maharashtra article is shown
    expect(find.text('महाराष्ट्र ताज्या घडामोडी'), findsOneWidget);
    expect(find.text('Insights'), findsOneWidget);
  });
}
