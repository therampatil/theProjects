import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/colors.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer(const Duration(seconds: 3), () {
      if (mounted) {
        context.go('/login');
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GestureDetector(
        onTap: () => context.go('/login'),
        child: Stack(
          children: [
            // Background Image with Tint
            Positioned.fill(
              child: ColorFiltered(
                colorFilter: ColorFilter.mode(
                  AppColors.primaryDark.withOpacity(0.6),
                  BlendMode.multiply,
                ),
                child: Image.asset(
                  'assets/Welcome Screen bg.jpeg',
                  fit: BoxFit.cover,
                ),
              ),
            ),
            
            // Gradient Overlay
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      const Color(0xFF1B2A3B).withOpacity(0.95), // Deeper Blue
                      const Color(0xFF2C3E50).withOpacity(0.8),
                      const Color(0xFF16222F).withOpacity(0.95),
                    ],
                    stops: const [0.0, 0.5, 1.0],
                  ),
                ),
              ),
            ),
            
            // Centered Logo
            Center(
              child: Stack(
                children: [
                  // ParQ Shadow (Shifted Left)
                  Transform.translate(
                    offset: const Offset(-8, 8),
                    child: const Text(
                      'ParQ',
                      style: TextStyle(
                        fontSize: 110, // Enlarged
                        fontWeight: FontWeight.w900,
                        color: Colors.black45,
                        letterSpacing: -3,
                      ),
                    ),
                  ),
                  // ParQ Main Text
                  const Text(
                    'ParQ',
                    style: TextStyle(
                      fontSize: 110, // Enlarged
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: -3,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
