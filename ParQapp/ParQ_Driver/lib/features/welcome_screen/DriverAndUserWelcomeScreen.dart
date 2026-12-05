import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../routers.dart';

class DriverAndUserWelcomeScreen extends StatelessWidget {
  const DriverAndUserWelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.topCenter,
            radius: 1.5,
            colors: [
              Color(0xff35506A),
              Color(0xff21384B),
              Color(0xff10161D),
            ],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              /// PARKING BAY DASHED BOUNDARY LINES (LEFT & RIGHT)
              Positioned.fill(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 55),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _parkingLineIndicator(),
                      _parkingLineIndicator(),
                    ],
                  ),
                ),
              ),

              /// PARKING SPOT NUMBER / STATUS BADGE (BACKGROUND TARMAC ELEMENT)
              Positioned(
                top: 18,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.06),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.12),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 7,
                          height: 7,
                          decoration: BoxDecoration(
                            color: const Color(0xffA0B2C6),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color:
                                    const Color(0xff6B7E96).withOpacity(0.6),
                                blurRadius: 6,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'PARQ SMART SENSOR • BAY A-01',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.75),
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              /// SENSOR SCANNING / RADAR WAVES (DOWNWARD TOWARD CAR)
              Positioned(
                top: 55,
                left: 0,
                right: 0,
                child: Center(
                  child: CustomPaint(
                    size: const Size(260, 100),
                    painter: _RadarWavePainter(),
                  ),
                ),
              ),

              /// PARQBOT IOT DEVICE
              Positioned(
                top: 52,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    decoration: BoxDecoration(
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xff6B7E96).withOpacity(0.35),
                          blurRadius: 25,
                          spreadRadius: 2,
                        ),
                        BoxShadow(
                          color: Colors.black.withOpacity(0.4),
                          blurRadius: 15,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Image.asset(
                      'assets/ParQbot1.png',
                      width: 88,
                      height: 88,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),

              /// REALISTIC CAR HEADLIGHTS BEAMS (PROJECTING FORWARD/UPWARD)
              Positioned(
                top: 80,
                left: 0,
                right: 0,
                child: Center(
                  child: SizedBox(
                    width: 220,
                    height: 120,
                    child: CustomPaint(
                      painter: _HeadlightsPainter(),
                    ),
                  ),
                ),
              ),

              /// CAR IMAGE WITH AMBIENT ROAD SHADOW
              Positioned(
                top: 135,
                left: 0,
                right: 0,
                child: Center(
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Under-car ground ambient shadow
                      Container(
                        width: 170,
                        height: 270,
                        margin: const EdgeInsets.only(top: 20),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(50),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.65),
                              blurRadius: 32,
                              spreadRadius: 8,
                            ),
                          ],
                        ),
                      ),
                      // Car Graphic
                      Image.asset(
                        'assets/Car.png',
                        width: 230,
                        height: 310,
                        fit: BoxFit.contain,
                      ),
                    ],
                  ),
                ),
              ),

              /// BOTTOM GLASS CARD
              Align(
                alignment: Alignment.bottomCenter,
                child: Container(
                  margin: const EdgeInsets.fromLTRB(18, 0, 18, 22),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(32),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 28,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(32),
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Color(0xff6B7E96),
                              Color(0xff233543),
                            ],
                          ),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.20),
                            width: 1.4,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.45),
                              blurRadius: 35,
                              offset: const Offset(0, 20),
                            ),
                          ],
                        ),
                        child: Stack(
                          clipBehavior: Clip.antiAlias,
                          children: [
                            /// SUBTLE INTERNAL GLASS LIGHT ACCENT (CONTAINED CLEANLY)
                            Positioned(
                              right: -40,
                              top: -20,
                              child: Transform.rotate(
                                angle: -0.3,
                                child: Container(
                                  width: 80,
                                  height: 220,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        Colors.white.withOpacity(0.12),
                                        Colors.transparent,
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),

                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const SizedBox(height: 4),

                                /// BRAND LOGO (CLEAN, NO HIGHLIGHT)
                                Image.asset(
                                  'assets/parq_logo.png',
                                  height: 64,
                                  fit: BoxFit.contain,
                                ),

                                const SizedBox(height: 10),

                                /// SUBTITLE
                                Text(
                                  'It Is More Than Just Parking',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.92),
                                    fontSize: 16.5,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 0.3,
                                    height: 1.25,
                                  ),
                                ),

                                const SizedBox(height: 28),

                                /// ACTION BUTTONS ROW
                                Row(
                                  children: [
                                    /// LOG IN BUTTON (PRIMARY GLASS)
                                    Expanded(
                                      child: _actionButton(
                                        icon: Icons.login_rounded,
                                        text: 'Log In',
                                        isPrimary: true,
                                        onTap: () {
                                          context.push(AppRoutes.driverLogin);
                                        },
                                      ),
                                    ),

                                    const SizedBox(width: 14),

                                    /// SIGN UP BUTTON (SECONDARY GLASS)
                                    Expanded(
                                      child: _actionButton(
                                        icon: Icons.person_add_alt_1_rounded,
                                        text: 'Sign Up',
                                        isPrimary: false,
                                        onTap: () {
                                          context.push(AppRoutes.signup);
                                        },
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 4),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// PARKING SPACE DASHED LINES WITH SMOOTH TOP/BOTTOM BLENDING
  Widget _parkingLineIndicator() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final totalHeight = constraints.maxHeight;
        final count = (totalHeight / 52).floor().clamp(1, 16);
        return Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: List.generate(
            count,
            (index) {
              // Fade out gently near top and bottom for perspective
              final progress = index / count;
              final opacity = (progress < 0.15)
                  ? 0.15 + (progress / 0.15) * 0.15
                  : (progress > 0.85)
                      ? 0.15 + ((1.0 - progress) / 0.15) * 0.15
                      : 0.30;

              return Container(
                width: 3.5,
                height: 26,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(opacity),
                  borderRadius: BorderRadius.circular(2),
                ),
              );
            },
          ),
        );
      },
    );
  }

  /// REFINED MODERN GLASS BUTTON
  Widget _actionButton({
    required IconData icon,
    required String text,
    required bool isPrimary,
    required VoidCallback onTap,
  }) {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isPrimary ? 0.35 : 0.2),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(28),
          splashColor: Colors.white.withOpacity(0.18),
          highlightColor: Colors.white.withOpacity(0.08),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isPrimary
                    ? [
                        Colors.white.withOpacity(0.25),
                        Colors.white.withOpacity(0.10),
                      ]
                    : [
                        Colors.white.withOpacity(0.12),
                        Colors.white.withOpacity(0.04),
                      ],
              ),
              border: Border.all(
                color: isPrimary
                    ? Colors.white.withOpacity(0.38)
                    : Colors.white.withOpacity(0.20),
                width: 1.3,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  color: Colors.white,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  text,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// CUSTOM PAINTER FOR SENSOR RADAR SCANNING ARCS
class _RadarWavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xff6B7E96).withOpacity(0.25)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    final center = Offset(size.width / 2, 20);

    // Radiating concentric detection waves
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: 35),
      0.4,
      2.34,
      false,
      paint,
    );

    paint.color = const Color(0xff6B7E96).withOpacity(0.15);
    paint.strokeWidth = 1.0;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: 65),
      0.5,
      2.14,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// CUSTOM PAINTER FOR ACCURATE CAR HEADLIGHTS BEAMS
class _HeadlightsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final leftBeam = Path()
      ..moveTo(size.width * 0.28, size.height) // Left front headlight origin
      ..lineTo(size.width * 0.12, 0)
      ..lineTo(size.width * 0.40, 0)
      ..close();

    final rightBeam = Path()
      ..moveTo(size.width * 0.72, size.height) // Right front headlight origin
      ..lineTo(size.width * 0.60, 0)
      ..lineTo(size.width * 0.88, 0)
      ..close();

    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.bottomCenter,
        end: Alignment.topCenter,
        colors: [
          Colors.white.withOpacity(0.22),
          Colors.white.withOpacity(0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawPath(leftBeam, paint);
    canvas.drawPath(rightBeam, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
