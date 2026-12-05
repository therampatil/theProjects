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
            colors: [Color(0xff35506A), Color(0xff21384B), Color(0xff10161D)],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              /// PARKING SPACE LINES (LEFT & RIGHT)
              Positioned.fill(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 65),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _parkingLineIndicator(),
                      _parkingLineIndicator(),
                    ],
                  ),
                ),
              ),

              /// LOGO (PARQBOT)
              Positioned(
                top: 35,
                left: 0,
                right: 0,
                child: Center(
                  child: Image.asset(
                    'assets/ParQbot1.png',
                    width: 95,
                    height: 95,
                    fit: BoxFit.contain,
                  ),
                ),
              ),

              /// HEADLIGHTS EFFECT
              Positioned(
                top: 160,
                left: 0,
                right: 0,
                child: Center(
                  child: SizedBox(
                    width: 300,
                    height: 200,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Transform.rotate(
                          angle: -0.35,
                          child: Container(
                            width: 110,
                            height: 170,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.white.withOpacity(.15),
                                  Colors.transparent,
                                ],
                              ),
                            ),
                          ),
                        ),
                        Transform.rotate(
                          angle: 0.35,
                          child: Container(
                            width: 110,
                            height: 170,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.white.withOpacity(.15),
                                  Colors.transparent,
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              /// CAR IMAGE
              Positioned(
                top: 120,
                left: 0,
                right: 0,
                child: Center(
                  child: Image.asset(
                    'assets/Car.png',
                    width: 240,
                    height: 320,
                    fit: BoxFit.contain,
                  ),
                ),
              ),

              /// BOTTOM PANEL
              Align(
                alignment: Alignment.bottomCenter,
                child: Container(
                  margin: const EdgeInsets.all(20),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 28,
                    vertical: 32,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(36),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xff6B7E96), Color(0xff233543)],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(.5),
                        blurRadius: 45,
                        offset: const Offset(0, 30),
                      ),
                    ],
                  ),
                  child: Stack(
                    children: [
                      /// GLASS REFLECTION
                      Positioned(
                        right: -15,
                        top: 0,
                        bottom: 0,
                        child: Transform.rotate(
                          angle: -.25,
                          child: Container(
                            width: 90,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.white.withOpacity(.15),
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
                          const SizedBox(height: 8),

                          /// PARQ TITLE
                          const Text(
                            'ParQ',
                            style: TextStyle(
                              fontSize: 72,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              letterSpacing: -2.5,
                              height: 1,
                            ),
                          ),

                          const SizedBox(height: 12),

                          /// SUBTITLE
                          const Text(
                            'It Is More Than Just Parking',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.3,
                              height: 1.3,
                            ),
                          ),

                          const SizedBox(height: 36),

                          /// BUTTONS ROW
                          Row(
                            children: [
                              /// DRIVER BUTTON
                              Expanded(
                                child: _glassButton(
                                  icon: Icons.person_outline,
                                  text: "Driver",
                                  onTap: () {
                                    context.go(AppRoutes.driverLogin);
                                  },
                                ),
                              ),

                              const SizedBox(width: 16),

                              /// AUTHORITY BUTTON
                              Expanded(
                                child: _glassButton(
                                  icon: Icons.admin_panel_settings_outlined,
                                  text: "Authority",
                                  onTap: () {
                                    context.go(AppRoutes.authorityHome);
                                  },
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 12),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// PARKING SPACE DASHED LINES
  Widget _parkingLineIndicator() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final totalHeight = constraints.maxHeight;
        final count = (totalHeight / 62).floor().clamp(1, 15);
        return Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: List.generate(
            count,
            (index) => Container(
              width: 3,
              height: 30,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(.28),
                borderRadius: BorderRadius.circular(1.5),
              ),
            ),
          ),
        );
      },
    );
  }

  /// GLASS MORPHISM BUTTON
  Widget _glassButton({
    required IconData icon,
    required String text,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(42),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            height: 88,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(42),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white.withOpacity(.14),
                  Colors.white.withOpacity(.04),
                ],
              ),
              border: Border.all(
                color: Colors.white.withOpacity(.15),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(.4),
                  blurRadius: 20,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: Colors.white, size: 24),
                const SizedBox(width: 10),
                Text(
                  text,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.2,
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
