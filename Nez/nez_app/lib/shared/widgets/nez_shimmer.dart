import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../../core/theme/nez_colors.dart';

/// Reusable Shimmer wrapper using NezColors for smooth skeleton loading.
class NezShimmer extends StatelessWidget {
  const NezShimmer({
    super.key,
    required this.child,
    this.baseColor,
    this.highlightColor,
  });

  final Widget child;
  final Color? baseColor;
  final Color? highlightColor;

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: baseColor ?? context.colors.strokeLight.withValues(alpha: 0.3),
      highlightColor: highlightColor ?? context.colors.canvas,
      child: child,
    );
  }
}

/// A standard shimmer block used inside skeleton layouts.
class NezShimmerBlock extends StatelessWidget {
  const NezShimmerBlock({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius = 8.0,
    this.margin = EdgeInsets.zero,
  });

  final double width;
  final double height;
  final double borderRadius;
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
    );
  }
}
