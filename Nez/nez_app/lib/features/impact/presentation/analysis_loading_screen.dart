import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/nez_colors.dart';
import '../../../core/theme/nez_typography.dart';
import '../../feed/data/feed_provider.dart';
import '../data/analysis_provider.dart';
import 'impact_screen.dart';

// ─────────────────────────────────────────────────────────────────────────────
// ANALYSIS LOADING SCREEN
//
// Shown when the user taps the arrow on a card whose analysis has not yet
// been generated. Polls the backend, shows an animated loading UI, and
// navigates to ImpactScreen once the data is ready.
// ─────────────────────────────────────────────────────────────────────────────
class AnalysisLoadingScreen extends ConsumerStatefulWidget {
  const AnalysisLoadingScreen({
    required this.article,
    required this.articleIndex,
    super.key,
  });

  final ApiArticle article;
  final int articleIndex;

  @override
  ConsumerState<AnalysisLoadingScreen> createState() =>
      _AnalysisLoadingScreenState();
}

class _AnalysisLoadingScreenState extends ConsumerState<AnalysisLoadingScreen>
    with TickerProviderStateMixin {
  // ── Animations ─────────────────────────────────────────────────────────────
  late AnimationController _barController;
  late AnimationController _pulseController;
  late AnimationController _textFadeController;
  late Animation<double> _barAnimation;
  late Animation<double> _pulseAnimation;
  late Animation<double> _textFadeAnimation;

  // ── Cycling status texts ────────────────────────────────────────────────────
  static const _statusMessages = [
    'Reading the story…',
    'Distilling context…',
    'Mapping the impact…',
    'Building your analysis…',
    'Almost there…',
  ];
  int _messageIndex = 0;
  Timer? _messageTimer;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();

    // Indeterminate progress bar animation
    _barController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
    _barAnimation = CurvedAnimation(parent: _barController, curve: Curves.easeInOut);

    // Subtle pulse on the icon
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 0.92, end: 1.08)
        .animate(CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut));

    // Text fade cycling
    _textFadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..forward();
    _textFadeAnimation = CurvedAnimation(parent: _textFadeController, curve: Curves.easeInOut);

    // Cycle through messages every 2.5 seconds
    _messageTimer = Timer.periodic(const Duration(milliseconds: 2500), (_) {
      if (!mounted) return;
      _textFadeController.reverse().then((_) {
        if (!mounted) return;
        setState(() {
          _messageIndex = (_messageIndex + 1) % _statusMessages.length;
        });
        _textFadeController.forward();
      });
    });
  }

  @override
  void dispose() {
    _barController.dispose();
    _pulseController.dispose();
    _textFadeController.dispose();
    _messageTimer?.cancel();
    super.dispose();
  }

  void _navigateToImpact(ApiArticle enrichedArticle) {
    if (_navigated) return;
    _navigated = true;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 400),
        pageBuilder: (_, animation, _) => FadeTransition(
          opacity: animation,
          child: ImpactScreen(
            article: enrichedArticle,
            articleIndex: widget.articleIndex,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final analysisAsync = ref.watch(analysisProvider(widget.article));

    // React to the async state
    analysisAsync.when(
      data: (result) {
        // Navigate after the current frame so build is not interrupted
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _navigateToImpact(result.article);
        });
      },
      error: (err, _) {
        // On error, navigate to impact screen anyway — it will show fallback text
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _navigateToImpact(widget.article);
        });
      },
      loading: () {},
    );

    return Scaffold(
      backgroundColor: context.colors.canvas,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            children: [
              Spacer(flex: 3),
              // ── Pulsing Nez icon ──────────────────────────────────────────
              ScaleTransition(
                scale: _pulseAnimation,
                child: Container(
                  width: 88,
                  height: 88,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [context.colors.lavender, context.colors.coral],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: context.colors.lavender.withValues(alpha: 0.4),
                        blurRadius: 30,
                        spreadRadius: 4,
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.auto_awesome_rounded,
                    color: Colors.white,
                    size: 38,
                  ),
                ),
              ),
              SizedBox(height: 36),
              // ── Heading ───────────────────────────────────────────────────
              Text(
                'Nez AI is analyzing\nthis story for you',
                textAlign: TextAlign.center,
                style: NezTextStyle.displayLarge(
                  fontSize: 24,
                  color: context.colors.ink,
                ).copyWith(height: 1.3),
              ),
              SizedBox(height: 12),
              Text(
                '"${widget.article.title}"',
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: NezTextStyle.subtitle(fontSize: 13).copyWith(
                  color: context.colors.muted,
                  fontStyle: FontStyle.italic,
                ),
              ),
              SizedBox(height: 48),
              // ── Animated progress bar ─────────────────────────────────────
              ClipRRect(
                borderRadius: BorderRadius.circular(100),
                child: SizedBox(
                  height: 5,
                  child: AnimatedBuilder(
                    animation: _barAnimation,
                    builder: (_, _) {
                      return LinearProgressIndicator(
                        value: null, // indeterminate
                        backgroundColor: context.colors.strokeLight,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Color.lerp(context.colors.lavender, context.colors.coral, _barAnimation.value)!,
                        ),
                        minHeight: 5,
                      );
                    },
                  ),
                ),
              ),
              SizedBox(height: 24),
              // ── Cycling status text ───────────────────────────────────────
              FadeTransition(
                opacity: _textFadeAnimation,
                child: Text(
                  _statusMessages[_messageIndex],
                  textAlign: TextAlign.center,
                  style: NezTextStyle.bodySmall(
                    color: context.colors.coral,
                    fontSize: 13,
                  ).copyWith(letterSpacing: 0.5, fontWeight: FontWeight.bold),
                ),
              ),
              Spacer(flex: 4),
              // ── Subtle footer ─────────────────────────────────────────────
              Text(
                'Powered by Nez AI · This may take a few seconds',
                textAlign: TextAlign.center,
                style: NezTextStyle.bodySmall(
                  color: context.colors.muted,
                  fontSize: 11,
                ),
              ),
              SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
