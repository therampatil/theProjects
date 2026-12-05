import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nez_app/core/theme/theme_provider.dart';
import 'package:nez_app/features/feed/data/feed_provider.dart';
import 'package:nez_app/shared/widgets/nez_story_share_sheet.dart';

void main() {
  testWidgets('NezStoryShareSheet renders story preview card with overview',
      (WidgetTester tester) async {
    final article = ApiArticle(
      id: 123,
      title: 'Sensex jumps 800 points as tech stocks rally',
      overview:
          'Indian markets gained sharply today led by strong buying in IT and financial stocks.',
      category: 'Business',
      source: 'The Hindu',
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: nezDarkTheme,
        home: Scaffold(
          body: NezStoryShareSheet(article: article),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Verify Title and Subtitle in Header
    expect(find.text('Share Story Card'), findsOneWidget);

    // Verify Instagram Story Button
    expect(find.text('Share to Instagram Story'), findsOneWidget);

    // Verify Overview header inside the graphic
    expect(find.text('STORY OVERVIEW'), findsOneWidget);

    // Verify Overview content inside graphic
    expect(
      find.text(
        'Indian markets gained sharply today led by strong buying in IT and financial stocks.',
      ),
      findsOneWidget,
    );

    // Verify secondary action buttons
    expect(find.text('Share Image'), findsOneWidget);
    expect(find.text('Copy Text'), findsOneWidget);
  });
}
