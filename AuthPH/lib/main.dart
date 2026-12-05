import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mavis/core/state/app_providers.dart';
import 'package:mavis/features/home/home_shell.dart';
import 'package:mavis/features/onboarding/onboarding_screen.dart';
import 'package:mavis/ui/theme/mavis_theme.dart';
import 'package:mavis/ui/widgets/mavis_logo.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: MavisApp()));
}

class MavisApp extends ConsumerStatefulWidget {
  const MavisApp({super.key});

  @override
  ConsumerState<MavisApp> createState() => _MavisAppState();
}

class _MavisAppState extends ConsumerState<MavisApp> {
  bool _splashMinimumElapsed = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(appBootstrapProvider.notifier).initialize());
    Timer(const Duration(milliseconds: 400), () {
      if (mounted) {
        setState(() => _splashMinimumElapsed = true);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final bootstrap = ref.watch(appBootstrapProvider);

    Widget home;
    if (!_splashMinimumElapsed || !bootstrap.initialized) {
      home = const _SplashScreen();
    } else if (!bootstrap.onboardingCompleted) {
      home = const OnboardingScreen();
    } else {
      home = const HomeShell();
    }

    return MaterialApp(
      title: 'MAVIS',
      debugShowCheckedModeBanner: false,
      theme: MavisTheme.light(),
      home: home,
    );
  }
}

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            MavisLogo(size: 72),
            SizedBox(height: 16),
            Text(
              'MAVIS',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                letterSpacing: 4,
              ),
            ),
            SizedBox(height: 6),
            Text(
              'Proof at the moment of capture.',
              style: TextStyle(
                fontSize: 13,
                color: MavisColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
