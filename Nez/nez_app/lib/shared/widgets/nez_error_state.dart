import 'package:flutter/material.dart';
import '../../core/theme/nez_colors.dart';
import '../../core/theme/nez_typography.dart';
import 'nez_bouncy_button.dart';

class NezErrorState extends StatelessWidget {
  const NezErrorState({
    required this.message,
    required this.onRetry,
    this.icon = Icons.wifi_off_rounded,
    super.key,
  });

  final String message;
  final VoidCallback onRetry;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: context.colors.card,
                shape: BoxShape.circle,
                border: Border.all(color: context.colors.strokeLight, width: 1.5),
              ),
              child: Center(
                child: Icon(
                  icon,
                  size: 32,
                  color: context.colors.coral,
                ),
              ),
            ),
            SizedBox(height: 20),
            Text(
              'Oops!',
              style: NezTextStyle.displayLarge(fontSize: 24),
            ),
            SizedBox(height: 8),
            Text(
              message,
              style: NezTextStyle.subtitle(),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 28),
            NezBouncyButton(
              onTap: onRetry,
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: context.colors.coral,
                  borderRadius: BorderRadius.circular(40),
                  border: Border.all(color: context.colors.strokeInk, width: 1.5),
                  boxShadow: [
                    BoxShadow(
                      color: context.colors.coralGlow,
                      blurRadius: 10,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Text(
                  'Try Again',
                  style: NezTextStyle.eyebrow(color: Colors.white, fontSize: 13),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
