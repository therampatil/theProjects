import 'package:flutter/material.dart';
import '../../core/theme/nez_colors.dart';
import '../../core/theme/nez_typography.dart';
import 'nez_logo.dart';

class NezPageHeader extends StatelessWidget {
  const NezPageHeader({
    required this.eyebrow,
    required this.title,
    this.trailing,
    super.key,
  });

  final String eyebrow;
  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                eyebrow.toUpperCase(),
                style: NezTextStyle.eyebrow(
                  color: context.colors.muted,
                  fontSize: 10,
                ),
              ),
              SizedBox(height: 2),
              Text(
                title,
                style: NezTextStyle.displayLarge(fontSize: 32),
              ),
            ],
          ),
          Spacer(),
          if (trailing != null) trailing! else NezLogo(height: 28),
        ],
    );
  }
}
