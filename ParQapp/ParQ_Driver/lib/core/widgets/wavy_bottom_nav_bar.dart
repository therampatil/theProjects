import 'dart:ui';
import 'package:flutter/material.dart';

class WavyBottomNavBar extends StatefulWidget {
  final int currentIndex;
  final Function(int) onTap;

  const WavyBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  State<WavyBottomNavBar> createState() => _WavyBottomNavBarState();
}

class _WavyBottomNavBarState extends State<WavyBottomNavBar> with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _notchAnimation;
  double _lastIndex = 0; // Default home (index 0)

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600), // Smooth fluid movement
    );
    _lastIndex = widget.currentIndex.toDouble();
    _notchAnimation = Tween<double>(begin: _lastIndex, end: _lastIndex).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeInOutExpo),
    );
  }

  @override
  void didUpdateWidget(WavyBottomNavBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentIndex != widget.currentIndex) {
      _notchAnimation = Tween<double>(
        begin: _lastIndex,
        end: widget.currentIndex.toDouble(),
      ).animate(
        CurvedAnimation(parent: _animController, curve: Curves.easeInOutExpo),
      );
      _lastIndex = widget.currentIndex.toDouble();
      _animController.reset();
      _animController.forward();
    }
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    double barHeight = 74.0;
    double iconSize = 29.0;
    final List<IconData> icons = [
      Icons.home_rounded, // Index 0: Home
      Icons.map_outlined, // Index 1: Map
      Icons.bookmark_outline, // Index 2: Saved
      Icons.person_outline, // Index 3: Profile
    ];

    return Positioned(
      bottom: 15,
      left: 15,
      right: 15,
      child: AnimatedBuilder(
        animation: _notchAnimation,
        builder: (context, child) {
          return SizedBox(
            height: barHeight + 50,
            child: Stack(
              alignment: Alignment.bottomCenter,
              clipBehavior: Clip.none,
              children: [
                // Blurred Glass Background with Smooth Animated Notch
                ClipRRect(
                  borderRadius: BorderRadius.circular(35),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                    child: CustomPaint(
                      size: Size(MediaQuery.of(context).size.width - 30, barHeight),
                      painter: WavyBarPainter(
                        activePercent: _notchAnimation.value,
                        totalItems: icons.length,
                      ),
                    ),
                  ),
                ),

                // Liquid Drop Indicator (Water Drop Effect)
                Positioned(
                  bottom: barHeight + 5,
                  left: 0,
                  right: 0,
                  child: IgnorePointer(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: List.generate(icons.length, (index) {
                          double distance = (_notchAnimation.value - index).abs();
                          double opacity = (1.0 - distance * 1.5).clamp(0.0, 1.0);
                          double scale = (1.0 - distance * 0.5).clamp(0.0, 1.0);

                          return Opacity(
                            opacity: opacity,
                            child: Transform.scale(
                              scale: scale,
                              child: Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(color: Colors.white70, blurRadius: 10, spreadRadius: 1),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                  ),
                ),

                // Icons Layer
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: List.generate(icons.length, (index) {
                      bool isActive = widget.currentIndex == index;
                      return GestureDetector(
                        onTap: () => widget.onTap(index),
                        behavior: HitTestBehavior.opaque,
                        child: SizedBox(
                          width: 68,
                          height: barHeight + 50,
                          child: Stack(
                            alignment: Alignment.center,
                            clipBehavior: Clip.none,
                            children: [
                              AnimatedPositioned(
                                duration: const Duration(milliseconds: 500),
                                curve: Curves.easeOutBack,
                                bottom: isActive ? 35 : 18,
                                child: AnimatedScale(
                                  duration: const Duration(milliseconds: 500),
                                  scale: isActive ? 1.0 : 0.85,
                                  child: AnimatedOpacity(
                                    duration: const Duration(milliseconds: 300),
                                    opacity: isActive ? 1.0 : 0.45,
                                    child: Container(
                                      padding: isActive
                                          ? const EdgeInsets.all(14)
                                          : EdgeInsets.zero,
                                      decoration: isActive
                                          ? BoxDecoration(
                                              shape: BoxShape.circle,
                                              gradient: const LinearGradient(
                                                begin: Alignment.topCenter,
                                                end: Alignment.bottomCenter,
                                                colors: [
                                                  Color(0xFF4A5D6B),
                                                  Color(0xFF1B262D)
                                                ],
                                              ),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: Colors.black
                                                      .withOpacity(0.5),
                                                  blurRadius: 12,
                                                  offset: const Offset(0, 5),
                                                ),
                                              ],
                                              border: Border.all(
                                                  color: Colors.white
                                                      .withOpacity(0.12),
                                                  width: 1.2),
                                            )
                                          : null,
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(40),
                                        child: Stack(
                                          alignment: Alignment.center,
                                          children: [
                                            if (isActive)
                                              Positioned(
                                                top: -8,
                                                left: 0,
                                                right: 0,
                                                child: Container(
                                                  height: 20,
                                                  decoration: BoxDecoration(
                                                    gradient: LinearGradient(
                                                      begin:
                                                          Alignment.topCenter,
                                                      end: Alignment
                                                          .bottomCenter,
                                                      colors: [
                                                        Colors.white
                                                            .withOpacity(0.2),
                                                        Colors.white
                                                            .withOpacity(0.0),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            Icon(
                                              icons[index],
                                              color: Colors.white,
                                              size: isActive ? 35 : iconSize,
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
                      );
                    }),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class WavyBarPainter extends CustomPainter {
  final double activePercent;
  final int totalItems;

  WavyBarPainter({required this.activePercent, required this.totalItems});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.04)
      ..style = PaintingStyle.fill;

    double itemWidth = size.width / totalItems;
    double centerX = (itemWidth * activePercent) + (itemWidth / 2);
    
    final path = Path();
    path.moveTo(0, 5); // Start slightly lower for cleaner top edge
    
    // Fluid Liquid Notch
    double notchWidth = 45.0;
    double notchDepth = 28.0;
    double curveControl = 22.0;

    path.lineTo(centerX - notchWidth, 0);
    path.cubicTo(
      centerX - curveControl, 0,
      centerX - curveControl, notchDepth,
      centerX, notchDepth,
    );
    path.cubicTo(
      centerX + curveControl, notchDepth,
      centerX + curveControl, 0,
      centerX + notchWidth, 0,
    );
    
    path.lineTo(size.width, 0); 
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();

    final borderPaint = Paint()
      ..color = Colors.white.withOpacity(0.1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    canvas.drawPath(path, paint);
    canvas.drawPath(path, borderPaint);
  }

  @override
  bool shouldRepaint(covariant WavyBarPainter oldDelegate) {
    return oldDelegate.activePercent != activePercent;
  }
}
