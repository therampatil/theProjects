import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';

class DropletShimmerButton extends StatefulWidget {
  final VoidCallback onTap;
  final String text;
  final IconData? icon;
  final double? width;
  final double height;

  const DropletShimmerButton({
    super.key,
    required this.onTap,
    required this.text,
    this.icon,
    this.width,
    this.height = 54.0,
  });

  @override
  State<DropletShimmerButton> createState() => _DropletShimmerButtonState();
}

class _DropletShimmerButtonState extends State<DropletShimmerButton>
    with TickerProviderStateMixin {
  late AnimationController _sweepController;
  late AnimationController _pulseController;
  late Animation<double> _sweepAnimation;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    
    // Controller for the diagonal sweeping shine
    _sweepController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();

    _sweepAnimation = Tween<double>(begin: -1.5, end: 2.5).animate(
      CurvedAnimation(
        parent: _sweepController,
        curve: Curves.easeInOutSine,
      ),
    );

    // Controller for the pulsing liquid droplet glow
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.0, end: 2 * math.pi).animate(
      CurvedAnimation(
        parent: _pulseController,
        curve: Curves.linear,
      ),
    );
  }

  @override
  void dispose() {
    _sweepController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: Listenable.merge([_sweepAnimation, _pulseAnimation]),
        builder: (context, child) {
          // Dynamic offset for the liquid droplet orb
          final double dx = 0.5 + 0.15 * math.sin(_pulseAnimation.value);
          final double dy = -0.4 + 0.10 * math.cos(_pulseAnimation.value);

          return Container(
            width: widget.width,
            height: widget.height,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(27),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF1B2329).withOpacity(0.4),
                  blurRadius: 15,
                  offset: const Offset(0, 8),
                ),
                BoxShadow(
                  color: Colors.white.withOpacity(0.02),
                  blurRadius: 2,
                  spreadRadius: -1,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(27),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                child: Stack(
                  children: [
                    // Base Glassmorphic Background Gradient
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(27),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.12),
                          width: 1.2,
                        ),
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            const Color(0xFF384954).withOpacity(0.35),
                            const Color(0xFF1E2830).withOpacity(0.20),
                          ],
                        ),
                      ),
                    ),

                    // Liquid Droplet Glow Highlight (Radial Gradient)
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: RadialGradient(
                            center: Alignment(dx, dy),
                            radius: 0.8,
                            colors: [
                              Colors.white.withOpacity(0.16),
                              Colors.white.withOpacity(0.0),
                            ],
                            stops: const [0.0, 1.0],
                          ),
                        ),
                      ),
                    ),

                    // Animated Diagonal Shine Sweeper
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment(_sweepAnimation.value - 0.5, -1.0),
                            end: Alignment(_sweepAnimation.value + 0.5, 1.0),
                            colors: [
                              Colors.transparent,
                              Colors.white.withOpacity(0.0),
                              Colors.white.withOpacity(0.24), // Droplet shine band
                              Colors.white.withOpacity(0.0),
                              Colors.transparent,
                            ],
                            stops: const [0.0, 0.38, 0.5, 0.62, 1.0],
                          ),
                        ),
                      ),
                    ),

                    // Micro droplet specular reflection
                    Positioned(
                      top: 6,
                      right: 24,
                      child: Container(
                        width: 8,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.25),
                          borderRadius: BorderRadius.circular(4),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.white.withOpacity(0.4),
                              blurRadius: 4,
                            )
                          ],
                        ),
                      ),
                    ),

                    // Button Content (Text & Icon)
                    Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (widget.icon != null) ...[
                            Icon(
                              widget.icon,
                              color: Colors.white.withOpacity(0.9),
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                          ],
                          Text(
                            widget.text,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
