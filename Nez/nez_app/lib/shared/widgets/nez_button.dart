import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/nez_colors.dart';
import '../../core/constants/design_constants.dart';

enum NezButtonVariant { filled, outlined, text }

/// Button component — three variants, matches mockup style.
class NezButton extends StatelessWidget {
  const NezButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = NezButtonVariant.filled,
    this.isLoading = false,
    this.isExpanded = true,
    this.isDestructive = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final NezButtonVariant variant;
  final bool isLoading;
  final bool isExpanded;

  /// When true (filled variant only) uses the error / destructive colour.
  final bool isDestructive;

  @override
  Widget build(BuildContext context) {
    final child = isLoading
        ? const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: Colors.white,
            ),
          )
        : Text(
            label,
            style: variant == NezButtonVariant.filled
                ? AppTextStyles.labelLarge.copyWith(color: Colors.white)
                : variant == NezButtonVariant.outlined
                    ? AppTextStyles.labelLarge.copyWith(color: context.colors.ink)
                    : AppTextStyles.labelMedium.copyWith(color: context.colors.muted),
          );

    switch (variant) {
      case NezButtonVariant.filled:
        return SizedBox(
          width: isExpanded ? double.infinity : null,
          height: DesignConstants.buttonHeight,
          child: ElevatedButton(
            onPressed: isLoading ? null : onPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: isDestructive
                  ? context.colors.error
                  : context.colors.coral,
              foregroundColor: Colors.white,
              disabledBackgroundColor: context.colors.strokeLight,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            child: child,
          ),
        );

      case NezButtonVariant.outlined:
        return SizedBox(
          width: isExpanded ? double.infinity : null,
          height: DesignConstants.buttonHeight,
          child: OutlinedButton(
            onPressed: isLoading ? null : onPressed,
            style: OutlinedButton.styleFrom(
              foregroundColor: context.colors.ink,
              side: BorderSide(color: context.colors.strokeLight, width: 1.5),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            child: Text(
              label,
              style: AppTextStyles.labelLarge.copyWith(
                color: context.colors.ink,
              ),
            ),
          ),
        );

      case NezButtonVariant.text:
        return TextButton(
          onPressed: isLoading ? null : onPressed,
          style: TextButton.styleFrom(foregroundColor: context.colors.muted),
          child: Text(
            label,
            style: AppTextStyles.labelMedium.copyWith(
              color: context.colors.muted,
            ),
          ),
        );
    }
  }
}
