import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Minimal monochrome MAVIS mark: matte-black tile with white viewfinder
/// brackets, a neutral-grey lens ring, and a crisp white center dot.
class MavisLogo extends StatelessWidget {
  const MavisLogo({
    super.key,
    this.size = 48,
    this.showBackground = true,
  });

  final double size;
  final bool showBackground;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'MAVIS logo',
      image: true,
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: _MavisLogoPainter(showBackground: showBackground),
        ),
      ),
    );
  }
}

class _MavisLogoPainter extends CustomPainter {
  const _MavisLogoPainter({required this.showBackground});

  final bool showBackground;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final s = math.min(w, h);

    if (showBackground) {
      final bgRect = RRect.fromRectAndRadius(
        Offset.zero & size,
        Radius.circular(s * 0.24),
      );
      canvas.drawRRect(
        bgRect,
        Paint()..color = const Color(0xFF0A0A0A),
      );
    }

    final stroke = math.max(1.8, s * 0.068);
    final pad = s * 0.24;
    final cornerLen = s * 0.16;

    final bracketColor = showBackground ? Colors.white : const Color(0xFF0A0A0A);
    final ringColor = showBackground ? const Color(0xFFA1A1AA) : const Color(0xFF71717A);

    final framePaint = Paint()
      ..color = bracketColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Top-left
    canvas.drawPath(
      Path()
        ..moveTo(pad, pad + cornerLen)
        ..lineTo(pad, pad)
        ..lineTo(pad + cornerLen, pad),
      framePaint,
    );
    // Top-right
    canvas.drawPath(
      Path()
        ..moveTo(w - pad - cornerLen, pad)
        ..lineTo(w - pad, pad)
        ..lineTo(w - pad, pad + cornerLen),
      framePaint,
    );
    // Bottom-left
    canvas.drawPath(
      Path()
        ..moveTo(pad, h - pad - cornerLen)
        ..lineTo(pad, h - pad)
        ..lineTo(pad + cornerLen, h - pad),
      framePaint,
    );
    // Bottom-right
    canvas.drawPath(
      Path()
        ..moveTo(w - pad - cornerLen, h - pad)
        ..lineTo(w - pad, h - pad)
        ..lineTo(w - pad, h - pad - cornerLen),
      framePaint,
    );

    final center = Offset(w / 2, h / 2);
    canvas.drawCircle(
      center,
      s * 0.145,
      Paint()
        ..color = ringColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke,
    );

    canvas.drawCircle(
      center,
      s * 0.048,
      Paint()..color = bracketColor,
    );
  }

  @override
  bool shouldRepaint(covariant _MavisLogoPainter oldDelegate) =>
      oldDelegate.showBackground != showBackground;
}
