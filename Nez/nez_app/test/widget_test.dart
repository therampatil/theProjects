import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nez_app/core/theme/theme_provider.dart';
import 'package:nez_app/shared/widgets/nez_card.dart';

void main() {
  testWidgets('NezCard renders child and responds to tap', (WidgetTester tester) async {
    bool tapped = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: nezLightTheme,
        home: Scaffold(
          body: NezCard(
            onTap: () {
              tapped = true;
            },
            child: const Text('Test Content'),
          ),
        ),
      ),
    );

    expect(find.text('Test Content'), findsOneWidget);
    await tester.tap(find.text('Test Content'));
    expect(tapped, isTrue);
  });
}
