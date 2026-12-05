import 'package:flutter/material.dart';

import '../../../core/theme/nez_colors.dart';
import '../../../core/theme/nez_typography.dart';
import '../../../shared/widgets/nez_card.dart';

/// "For You" tab content — shown inside ExploreScreen (no own Scaffold).
class ForYouScreen extends StatelessWidget {
  const ForYouScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            NezCard(
              padding: EdgeInsets.zero,
              color: context.colors.card,
              border: Border.all(color: context.colors.strokeLight, width: 1.5),
              child: Container(
                width: 72,
                height: 72,
                alignment: Alignment.center,
                child: Icon(
                  Icons.auto_awesome_rounded,
                  size: 32,
                  color: context.colors.muted,
                ),
              ),
            ),
            SizedBox(height: 20),
            Text(
              'Coming Soon',
              textAlign: TextAlign.center,
              style: NezTextStyle.displayLarge(fontSize: 22),
            ),
            SizedBox(height: 10),
            Text(
              'We are working on a personalized feed just for you.',
              textAlign: TextAlign.center,
              style: NezTextStyle.subtitle(fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}
