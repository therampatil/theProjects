import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/theme/nez_colors.dart';
import '../data/fake_news_game_model.dart';
import '../data/fake_news_game_provider.dart';

const Color _gameRealColor = Color(0xFF2EAA6D);
const Color _gameFakeColor = Color(0xFFE84D4D);

// ──────────────────────────────────────────────────────────────────────────────
// GAME SCREEN — "Real or Fake?"
// ──────────────────────────────────────────────────────────────────────────────

class FakeNewsGameScreen extends ConsumerStatefulWidget {
  const FakeNewsGameScreen({super.key});

  @override
  ConsumerState<FakeNewsGameScreen> createState() => _FakeNewsGameScreenState();
}

class _FakeNewsGameScreenState extends ConsumerState<FakeNewsGameScreen>
    with TickerProviderStateMixin {
  int _currentIndex = 0;
  final List<CardResult> _results = [];
  bool _isAnswered = false;
  bool _isRevealingVerdict = false;
  bool? _revealedAnswer;

  late AnimationController _entryController;
  late Animation<double> _entryFadeAnimation;
  late Animation<double> _scaleAnimation;

  late AnimationController _stampController;
  late Animation<double> _stampScaleAnimation;

  Offset _dragOffset = Offset.zero;
  bool _isDragging = false;

  static const double _swipeThreshold = 95.0;

  @override
  void initState() {
    super.initState();
    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );
    _entryFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _entryController, curve: Curves.easeOut),
    );
    _scaleAnimation = Tween<double>(begin: 0.90, end: 1.0).animate(
      CurvedAnimation(parent: _entryController, curve: Curves.easeOutBack),
    );

    _stampController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
    );
    _stampScaleAnimation = Tween<double>(begin: 1.6, end: 1.0).animate(
      CurvedAnimation(parent: _stampController, curve: Curves.elasticOut),
    );

    _entryController.forward();
  }

  @override
  void dispose() {
    _entryController.dispose();
    _stampController.dispose();
    super.dispose();
  }

  void _onDragUpdate(DragUpdateDetails details) {
    if (_isAnswered || _isRevealingVerdict) return;
    setState(() {
      _isDragging = true;
      _dragOffset += details.delta;
    });
  }

  void _onDragEnd(DragEndDetails details, List<GameCard> cards) {
    if (_isAnswered || _isRevealingVerdict) return;
    final dx = _dragOffset.dx;
    if (dx.abs() > _swipeThreshold) {
      final answeredReal = dx > 0;
      _submitAnswer(cards, answeredReal);
    } else {
      _snapBack();
    }
  }

  void _snapBack() {
    setState(() {
      _dragOffset = Offset.zero;
      _isDragging = false;
    });
  }

  void _submitAnswer(List<GameCard> cards, bool answeredReal) {
    if (_isAnswered || _isRevealingVerdict || _currentIndex >= cards.length) return;

    final card = cards[_currentIndex];
    final isCorrect = (answeredReal == card.isReal);

    if (isCorrect) {
      HapticFeedback.heavyImpact();
    } else {
      HapticFeedback.vibrate();
    }

    final result = CardResult(card: card, userAnsweredReal: answeredReal);
    _results.add(result);

    setState(() {
      _isAnswered = true;
      _isRevealingVerdict = true;
      _revealedAnswer = answeredReal;
      _isDragging = false;
      _dragOffset = Offset.zero;
    });

    _stampController.forward(from: 0.0);

    // Give player 880ms to absorb the verdict reveal before transitioning
    Future.delayed(const Duration(milliseconds: 880), () {
      if (!mounted) return;

      setState(() {
        _isRevealingVerdict = false;
        // Fly card off-screen in answer direction
        _dragOffset = Offset(answeredReal ? 650 : -650, 0);
      });

      Future.delayed(const Duration(milliseconds: 280), () {
        if (!mounted) return;
        if (_currentIndex + 1 >= cards.length) {
          final gameResult = GameResult(
            cards: cards,
            results: List.unmodifiable(_results),
            completedAt: DateTime.now(),
          );
          // Persist game statistics
          ref.read(gameStatsProvider.notifier).recordGameCompletion(gameResult);

          Navigator.of(context).pushReplacement(
            _slideRoute(FakeNewsGameResultScreen(result: gameResult)),
          );
        } else {
          setState(() {
            _currentIndex++;
            _isAnswered = false;
            _revealedAnswer = null;
            _dragOffset = Offset.zero;
            _isDragging = false;
          });
          _stampController.reset();
          _entryController.reset();
          _entryController.forward();
        }
      });
    });
  }

  double get _swipeRotation {
    if (!_isDragging) return 0.0;
    return (_dragOffset.dx / 380.0) * (math.pi / 10);
  }

  PageRoute<T> _slideRoute<T>(Widget child) {
    return PageRouteBuilder<T>(
      pageBuilder: (context, animation, secondaryAnimation) => child,
      transitionsBuilder: (context, anim, secondaryAnimation, child) {
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(1, 0),
            end: Offset.zero,
          ).animate(CurvedAnimation(parent: anim, curve: Curves.easeOutCubic)),
          child: child,
        );
      },
      transitionDuration: const Duration(milliseconds: 380),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cardsAsync = ref.watch(fakeNewsGameProvider);
    final stats = ref.watch(gameStatsProvider);
    final colors = context.colors;

    return Scaffold(
      backgroundColor: colors.canvas,
      body: SafeArea(
        child: cardsAsync.when(
          loading: () => _buildLoading(colors),
          error: (e, _) => _buildError(colors),
          data: (cards) => _buildGame(context, cards, stats, colors),
        ),
      ),
    );
  }

  Widget _buildGame(
    BuildContext context,
    List<GameCard> cards,
    GameStats stats,
    NezThemeExtension colors,
  ) {
    if (_currentIndex >= cards.length) return const SizedBox.shrink();
    final card = cards[_currentIndex];

    return Column(
      children: [
        // ── Top Header & Round Indicator ──────────────────────────────────
        _GameTopBar(
          colors: colors,
          current: _currentIndex + 1,
          total: cards.length,
          results: _results,
          streak: stats.currentStreak,
          onClose: () => Navigator.of(context).pop(),
        ),
        const SizedBox(height: 6),

        // ── Swipe Guidance Labels ─────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _SwipeGuidancePill(
                label: '◀ BUST FAKE',
                color: _gameFakeColor,
                opacity: _isDragging && _dragOffset.dx < -15
                    ? (_dragOffset.dx.abs() / _swipeThreshold).clamp(0.0, 1.0)
                    : 0.0,
              ),
              _SwipeGuidancePill(
                label: 'VERIFY REAL ▶',
                color: _gameRealColor,
                opacity: _isDragging && _dragOffset.dx > 15
                    ? (_dragOffset.dx.abs() / _swipeThreshold).clamp(0.0, 1.0)
                    : 0.0,
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),

        // ── Card Stack ────────────────────────────────────────────────────
        Expanded(
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Next card peeking behind in the deck
              if (_currentIndex + 1 < cards.length) ...[
                Transform.scale(
                  scale: 0.94,
                  child: Transform.translate(
                    offset: const Offset(0, 14),
                    child: _buildDeckUnderlay(colors),
                  ),
                ),
              ],

              // Active Draggable Card
              GestureDetector(
                onPanUpdate: _onDragUpdate,
                onPanEnd: (d) => _onDragEnd(d, cards),
                child: AnimatedBuilder(
                  animation: _entryController,
                  builder: (context, child) {
                    final scale = _isAnswered ? 1.0 : _scaleAnimation.value;
                    final opacity = _isAnswered ? 1.0 : _entryFadeAnimation.value;
                    return Opacity(
                      opacity: opacity,
                      child: Transform.scale(scale: scale, child: child),
                    );
                  },
                  child: AnimatedContainer(
                    duration: _isDragging
                        ? Duration.zero
                        : const Duration(milliseconds: 320),
                    curve: Curves.easeOutCubic,
                    transform: Matrix4.translationValues(
                      _dragOffset.dx,
                      _dragOffset.dy,
                      0,
                    )..rotateZ(_swipeRotation),
                    transformAlignment: Alignment.center,
                    child: _GameCard(
                      card: card,
                      colors: colors,
                      isDragging: _isDragging,
                      dragDx: _dragOffset.dx,
                      isRevealingVerdict: _isRevealingVerdict,
                      userAnsweredReal: _revealedAnswer,
                      stampAnimation: _stampScaleAnimation,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // ── Bottom Action Arcade Buttons ──────────────────────────────────
        _ActionButtons(
          colors: colors,
          disabled: _isAnswered || _isRevealingVerdict,
          onFake: () => _submitAnswer(cards, false),
          onReal: () => _submitAnswer(cards, true),
        ),
        const SizedBox(height: 18),
      ],
    );
  }

  Widget _buildDeckUnderlay(NezThemeExtension colors) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 24),
      height: 420,
      decoration: BoxDecoration(
        color: colors.card.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: colors.strokeLight, width: 1.6),
        boxShadow: [
          BoxShadow(
            color: colors.ink.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
    );
  }

  Widget _buildLoading(NezThemeExtension colors) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: colors.card,
              shape: BoxShape.circle,
              border: Border.all(color: colors.strokeLight, width: 2),
            ),
            child: Center(
              child: SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(
                  color: colors.coral,
                  strokeWidth: 3.0,
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'INVESTIGATING DAILY CLAIMS...',
            style: GoogleFonts.nunito(
              color: colors.coral,
              fontSize: 12,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Preparing today\'s 5-card fact check deck',
            style: GoogleFonts.nunito(
              color: colors.muted,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildError(NezThemeExtension colors) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: colors.card,
                shape: BoxShape.circle,
                border: Border.all(color: colors.strokeLight, width: 2),
              ),
              child: Text('⚡', style: TextStyle(fontSize: 40)),
            ),
            const SizedBox(height: 20),
            Text(
              'Could Not Load The Dossier',
              style: GoogleFonts.playfairDisplay(
                color: colors.ink,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Unable to fetch today\'s game deck.\nTap below to retry loading.',
              textAlign: TextAlign.center,
              style: GoogleFonts.nunito(
                color: colors.muted,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 24),
            GestureDetector(
              onTap: () => ref.invalidate(fakeNewsGameProvider),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                decoration: BoxDecoration(
                  color: colors.coral,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: colors.ink.withValues(alpha: 0.15),
                      blurRadius: 0,
                      offset: const Offset(4, 4),
                    ),
                  ],
                ),
                child: Text(
                  '🔄  Try Again',
                  style: GoogleFonts.nunito(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 15,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
// TOP BAR WITH ROUND CAPSULES & STREAK
// ──────────────────────────────────────────────────────────────────────────────

class _GameTopBar extends StatelessWidget {
  const _GameTopBar({
    required this.colors,
    required this.current,
    required this.total,
    required this.results,
    required this.streak,
    required this.onClose,
  });

  final NezThemeExtension colors;
  final int current;
  final int total;
  final List<CardResult> results;
  final int streak;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 4),
      child: Column(
        children: [
          Row(
            children: [
              // Tactile close button
              GestureDetector(
                onTap: onClose,
                child: Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: colors.card,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: colors.strokeLight, width: 1.8),
                    boxShadow: [
                      BoxShadow(
                        color: colors.ink.withValues(alpha: 0.08),
                        blurRadius: 0,
                        offset: const Offset(3, 3),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.close_rounded,
                    color: colors.ink,
                    size: 20,
                  ),
                ),
              ),
              const SizedBox(width: 12),

              // Title & case status
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'REAL OR FAKE?',
                          style: GoogleFonts.nunito(
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                            color: colors.coral,
                            letterSpacing: 1.2,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: colors.coral.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'LIVE',
                            style: GoogleFonts.nunito(
                              fontSize: 9,
                              fontWeight: FontWeight.w900,
                              color: colors.coral,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Text(
                      'Case $current of $total',
                      style: GoogleFonts.nunito(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: colors.muted,
                      ),
                    ),
                  ],
                ),
              ),

              // Streak badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: colors.card,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: colors.strokeLight, width: 1.6),
                  boxShadow: [
                    BoxShadow(
                      color: colors.ink.withValues(alpha: 0.05),
                      blurRadius: 0,
                      offset: const Offset(2, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    const Text('🔥', style: TextStyle(fontSize: 14)),
                    const SizedBox(width: 4),
                    Text(
                      streak > 0 ? '$streak Streak' : 'Daily Deck',
                      style: GoogleFonts.nunito(
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        color: colors.ink,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Segmented progress pills
          Row(
            children: List.generate(total, (i) {
              final isAnswered = i < results.length;
              final isCurrent = i == (current - 1) && !isAnswered;
              final isCorrect = isAnswered && results[i].isCorrect;

              Color pillColor;
              Widget? iconWidget;

              if (isAnswered) {
                pillColor = isCorrect ? _gameRealColor : _gameFakeColor;
                iconWidget = Icon(
                  isCorrect ? Icons.check_rounded : Icons.close_rounded,
                  size: 11,
                  color: Colors.white,
                );
              } else if (isCurrent) {
                pillColor = colors.coral;
                iconWidget = null;
              } else {
                pillColor = colors.strokeLight;
                iconWidget = null;
              }

              return Expanded(
                child: Container(
                  margin: EdgeInsets.only(
                    left: i == 0 ? 0 : 4,
                    right: i == total - 1 ? 0 : 4,
                  ),
                  height: 10,
                  decoration: BoxDecoration(
                    color: pillColor,
                    borderRadius: BorderRadius.circular(99),
                    border: isCurrent
                        ? Border.all(color: Colors.white.withValues(alpha: 0.8), width: 1.2)
                        : null,
                    boxShadow: isAnswered || isCurrent
                        ? [
                            BoxShadow(
                              color: pillColor.withValues(alpha: 0.4),
                              blurRadius: 6,
                              offset: const Offset(0, 1),
                            ),
                          ]
                        : null,
                  ),
                  child: Center(child: iconWidget),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
// GAME CARD WIDGET WITH RUBBER STAMP & DOSSIER AESTHETICS
// ──────────────────────────────────────────────────────────────────────────────

class _GameCard extends StatelessWidget {
  const _GameCard({
    required this.card,
    required this.colors,
    required this.isDragging,
    required this.dragDx,
    required this.isRevealingVerdict,
    required this.userAnsweredReal,
    required this.stampAnimation,
  });

  final GameCard card;
  final NezThemeExtension colors;
  final bool isDragging;
  final double dragDx;
  final bool isRevealingVerdict;
  final bool? userAnsweredReal;
  final Animation<double> stampAnimation;

  Color _getCategoryColor(String cat) {
    final lower = cat.toLowerCase();
    if (lower.contains('science') || lower.contains('space')) return const Color(0xFF2EAA6D);
    if (lower.contains('tech')) return const Color(0xFF3898EC);
    if (lower.contains('business') || lower.contains('economy')) return const Color(0xFFF39C12);
    if (lower.contains('edu')) return const Color(0xFF8E44AD);
    if (lower.contains('sport')) return const Color(0xFFE67E22);
    if (lower.contains('legal')) return const Color(0xFF16A085);
    return colors.coral;
  }

  String _getCategoryIcon(String cat) {
    final lower = cat.toLowerCase();
    if (lower.contains('science') || lower.contains('space')) return '🚀';
    if (lower.contains('tech')) return '⚡';
    if (lower.contains('business') || lower.contains('economy')) return '📈';
    if (lower.contains('edu')) return '🎓';
    if (lower.contains('sport')) return '🏏';
    if (lower.contains('legal')) return '⚖️';
    return '📰';
  }

  @override
  Widget build(BuildContext context) {
    final catColor = _getCategoryColor(card.category);
    final catIcon = _getCategoryIcon(card.category);

    // Active drag tint
    final isDraggingReal = isDragging && dragDx > 20;
    final isDraggingFake = isDragging && dragDx < -20;

    // Glowing border color during reveal or drag
    Color borderColor = colors.strokeLight;
    List<BoxShadow> shadows = [
      BoxShadow(
        color: colors.ink.withValues(alpha: 0.08),
        blurRadius: 20,
        offset: const Offset(0, 8),
      ),
      BoxShadow(
        color: colors.ink.withValues(alpha: 0.08),
        blurRadius: 0,
        offset: const Offset(5, 5),
      ),
    ];

    if (isRevealingVerdict && userAnsweredReal != null) {
      final isCorrect = userAnsweredReal == card.isReal;
      final glowColor = isCorrect ? _gameRealColor : _gameFakeColor;
      borderColor = glowColor;
      shadows = [
        BoxShadow(
          color: glowColor.withValues(alpha: 0.40),
          blurRadius: 26,
          spreadRadius: 2,
          offset: const Offset(0, 4),
        ),
        BoxShadow(
          color: colors.ink.withValues(alpha: 0.12),
          blurRadius: 0,
          offset: const Offset(6, 6),
        ),
      ];
    } else if (isDraggingReal) {
      borderColor = _gameRealColor.withValues(alpha: 0.7);
      shadows.add(
        BoxShadow(
          color: _gameRealColor.withValues(alpha: 0.25),
          blurRadius: 18,
          spreadRadius: 1,
        ),
      );
    } else if (isDraggingFake) {
      borderColor = _gameFakeColor.withValues(alpha: 0.7);
      shadows.add(
        BoxShadow(
          color: _gameFakeColor.withValues(alpha: 0.25),
          blurRadius: 18,
          spreadRadius: 1,
        ),
      );
    }

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: borderColor, width: isRevealingVerdict ? 2.6 : 1.8),
        boxShadow: shadows,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Stack(
          children: [
            // Retro newspaper texture lines / subtle header strip
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Container(
                height: 5,
                color: catColor.withValues(alpha: 0.8),
              ),
            ),

            // Card Body Content
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 22, 22, 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // ── Category & Dossier Metadata Header ───────────────────
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: catColor.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: catColor.withValues(alpha: 0.5),
                            width: 1.2,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(catIcon, style: const TextStyle(fontSize: 12)),
                            const SizedBox(width: 5),
                            Text(
                              card.category.toUpperCase(),
                              style: GoogleFonts.nunito(
                                fontSize: 11,
                                fontWeight: FontWeight.w900,
                                color: catColor,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                        decoration: BoxDecoration(
                          color: colors.canvas,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: colors.strokeLight, width: 1.2),
                        ),
                        child: Text(
                          'CASE #${card.id.toString().padLeft(3, '0')}',
                          style: GoogleFonts.nunito(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: colors.muted,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  // ── Newspaper / Investigative Headline ──────────────────
                  Text(
                    '"${card.headline}"',
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: colors.ink,
                      height: 1.38,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // ── Perforated Divider ──────────────────────────────────
                  Row(
                    children: List.generate(
                      24,
                      (i) => Expanded(
                        child: Container(
                          height: 1.5,
                          color: i % 2 == 0 ? colors.strokeLight : Colors.transparent,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // ── Source Line & Classification ────────────────────────
                  Row(
                    children: [
                      Icon(
                        Icons.fingerprint_rounded,
                        size: 16,
                        color: colors.muted,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'SOURCE REDACTED • VERIFICATION PENDING',
                          style: GoogleFonts.nunito(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: colors.muted,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // ── Drag Watermark Stamp (appears while dragging) ─────────────
            if (isDragging) ...[
              if (dragDx > 25)
                Positioned(
                  top: 24,
                  right: 20,
                  child: Opacity(
                    opacity: (dragDx / 100.0).clamp(0.0, 0.85),
                    child: Transform.rotate(
                      angle: -0.15,
                      child: _RubberStampBox(
                        text: 'REAL',
                        color: _gameRealColor,
                        icon: Icons.check_circle_outline_rounded,
                      ),
                    ),
                  ),
                ),
              if (dragDx < -25)
                Positioned(
                  top: 24,
                  left: 20,
                  child: Opacity(
                    opacity: (dragDx.abs() / 100.0).clamp(0.0, 0.85),
                    child: Transform.rotate(
                      angle: 0.15,
                      child: _RubberStampBox(
                        text: 'FAKE',
                        color: _gameFakeColor,
                        icon: Icons.cancel_outlined,
                      ),
                    ),
                  ),
                ),
            ],

            // ── Instant Stamp Reveal Overlay ──────────────────────────────
            if (isRevealingVerdict && userAnsweredReal != null) ...[
              Positioned.fill(
                child: Container(
                  color: colors.card.withValues(alpha: 0.90),
                  padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ScaleTransition(
                          scale: stampAnimation,
                          child: Transform.rotate(
                            angle: -0.12,
                            child: _VerdictStamp(
                              isReal: card.isReal,
                              userAnsweredReal: userAnsweredReal!,
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: colors.canvas,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: colors.strokeLight),
                          ),
                          child: Text(
                            card.explanation,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: GoogleFonts.nunito(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: colors.ink,
                              height: 1.35,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _RubberStampBox extends StatelessWidget {
  const _RubberStampBox({
    required this.text,
    required this.color,
    required this.icon,
  });

  final String text;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color, width: 2.8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 6),
          Text(
            text,
            style: GoogleFonts.nunito(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: color,
              letterSpacing: 1.0,
            ),
          ),
        ],
      ),
    );
  }
}

class _VerdictStamp extends StatelessWidget {
  const _VerdictStamp({
    required this.isReal,
    required this.userAnsweredReal,
  });

  final bool isReal;
  final bool userAnsweredReal;

  @override
  Widget build(BuildContext context) {
    final isCorrect = (userAnsweredReal == isReal);
    final stampColor = isReal ? _gameRealColor : _gameFakeColor;
    final stampText = isReal ? 'VERIFIED REAL' : 'BUSTED FAKE';
    final calloutText = isCorrect ? '🎯 BINGO! YOU CALLED IT' : '⚠️ FOOLED! YOU MISSED IT';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
      decoration: BoxDecoration(
        color: stampColor.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: stampColor, width: 3.5),
        boxShadow: [
          BoxShadow(
            color: stampColor.withValues(alpha: 0.35),
            blurRadius: 18,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isReal ? Icons.check_circle_rounded : Icons.dangerous_rounded,
                color: stampColor,
                size: 26,
              ),
              const SizedBox(width: 8),
              Text(
                stampText,
                style: GoogleFonts.nunito(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: stampColor,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            calloutText,
            style: GoogleFonts.nunito(
              fontSize: 11,
              fontWeight: FontWeight.w900,
              color: stampColor,
              letterSpacing: 0.8,
            ),
          ),
        ],
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
// GUIDANCE PILL
// ──────────────────────────────────────────────────────────────────────────────

class _SwipeGuidancePill extends StatelessWidget {
  const _SwipeGuidancePill({
    required this.label,
    required this.color,
    required this.opacity,
  });

  final String label;
  final Color color;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: opacity,
      duration: const Duration(milliseconds: 90),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withValues(alpha: 0.5), width: 1.6),
        ),
        child: Text(
          label,
          style: GoogleFonts.nunito(
            fontSize: 11,
            fontWeight: FontWeight.w900,
            color: color,
            letterSpacing: 0.6,
          ),
        ),
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
// BOTTOM 3D ACTION BUTTONS
// ──────────────────────────────────────────────────────────────────────────────

class _ActionButtons extends StatelessWidget {
  const _ActionButtons({
    required this.colors,
    required this.disabled,
    required this.onFake,
    required this.onReal,
  });

  final NezThemeExtension colors;
  final bool disabled;
  final VoidCallback onFake;
  final VoidCallback onReal;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Expanded(
            child: _ArcadeBtn(
              label: 'FAKE',
              icon: Icons.close_rounded,
              color: _gameFakeColor,
              cardColor: colors.card,
              disabled: disabled,
              onTap: onFake,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: _ArcadeBtn(
              label: 'REAL',
              icon: Icons.check_rounded,
              color: _gameRealColor,
              cardColor: colors.card,
              disabled: disabled,
              onTap: onReal,
            ),
          ),
        ],
      ),
    );
  }
}

class _ArcadeBtn extends StatefulWidget {
  const _ArcadeBtn({
    required this.label,
    required this.icon,
    required this.color,
    required this.cardColor,
    required this.disabled,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final Color cardColor;
  final bool disabled;
  final VoidCallback onTap;

  @override
  State<_ArcadeBtn> createState() => _ArcadeBtnState();
}

class _ArcadeBtnState extends State<_ArcadeBtn> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final effectiveOffset = _pressed ? const Offset(1, 1) : const Offset(4, 4);

    return GestureDetector(
      onTapDown: widget.disabled ? null : (_) => setState(() => _pressed = true),
      onTapUp: widget.disabled
          ? null
          : (_) {
              setState(() => _pressed = false);
              widget.onTap();
            },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 90),
        height: 58,
        transform: Matrix4.translationValues(
          _pressed ? 2 : 0,
          _pressed ? 2 : 0,
          0,
        ),
        decoration: BoxDecoration(
          color: widget.disabled
              ? widget.cardColor.withValues(alpha: 0.6)
              : widget.color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: widget.disabled
                ? widget.color.withValues(alpha: 0.3)
                : widget.color,
            width: 2.2,
          ),
          boxShadow: widget.disabled
              ? []
              : [
                  BoxShadow(
                    color: widget.color.withValues(alpha: 0.28),
                    blurRadius: 0,
                    offset: effectiveOffset,
                  ),
                ],
        ),
        child: Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                widget.icon,
                color: widget.disabled
                    ? widget.color.withValues(alpha: 0.4)
                    : widget.color,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                widget.label,
                style: GoogleFonts.nunito(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: widget.disabled
                      ? widget.color.withValues(alpha: 0.4)
                      : widget.color,
                  letterSpacing: 0.8,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
// RESULT SCREEN — ELEVATED GAMIFIED DOSSIER WITH SHARING
// ──────────────────────────────────────────────────────────────────────────────

class FakeNewsGameResultScreen extends ConsumerStatefulWidget {
  const FakeNewsGameResultScreen({super.key, required this.result});
  final GameResult result;

  @override
  ConsumerState<FakeNewsGameResultScreen> createState() =>
      _FakeNewsGameResultScreenState();
}

class _FakeNewsGameResultScreenState
    extends ConsumerState<FakeNewsGameResultScreen>
    with TickerProviderStateMixin {
  late AnimationController _scoreController;
  late AnimationController _listController;
  late Animation<double> _scoreAnim;

  @override
  void initState() {
    super.initState();
    _scoreController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _listController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _scoreAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _scoreController, curve: Curves.easeOutBack),
    );

    _scoreController.forward();
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) _listController.forward();
    });
  }

  @override
  void dispose() {
    _scoreController.dispose();
    _listController.dispose();
    super.dispose();
  }

  void _shareResult(BuildContext context, GameStats stats) {
    final r = widget.result;
    final shareText = '''
🕵️ Nez Fact-Check Report: ${r.score}/${r.total} (${r.accuracyPercent}% Accuracy)
${r.emojiGrid}
${r.grade}
🔥 Daily Streak: ${stats.currentStreak} Days

Can you spot today's fake news?
Play on Nez News App!
''';

    HapticFeedback.mediumImpact();
    Clipboard.setData(ClipboardData(text: shareText));
    Share.share(shareText, subject: 'Nez Real or Fake Score');

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Copied result & emoji grid to clipboard! 📋',
          style: GoogleFonts.nunito(fontWeight: FontWeight.w700),
        ),
        backgroundColor: context.colors.ink,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final stats = ref.watch(gameStatsProvider);
    final r = widget.result;

    return Scaffold(
      backgroundColor: colors.canvas,
      body: SafeArea(
        child: Column(
          children: [
            // ── Top Header ────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
              child: Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'INVESTIGATION CLOSED',
                        style: GoogleFonts.nunito(
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                          color: colors.coral,
                          letterSpacing: 1.2,
                        ),
                      ),
                      Text(
                        'Fact-Check Debrief',
                        style: GoogleFonts.nunito(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: colors.ink,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: colors.card,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: colors.strokeLight, width: 1.8),
                        boxShadow: [
                          BoxShadow(
                            color: colors.ink.withValues(alpha: 0.06),
                            blurRadius: 0,
                            offset: const Offset(3, 3),
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.close_rounded,
                        color: colors.ink,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // ── Scrollable Body ───────────────────────────────────────────
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Score Hero Banner
                    ScaleTransition(
                      scale: _scoreAnim,
                      child: _ScoreHero(
                        result: r,
                        stats: stats,
                        colors: colors,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Share & Replay Buttons
                    Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: GestureDetector(
                            onTap: () => _shareResult(context, stats),
                            child: Container(
                              height: 52,
                              decoration: BoxDecoration(
                                color: colors.coral,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: colors.ink.withValues(alpha: 0.15),
                                    blurRadius: 0,
                                    offset: const Offset(3, 3),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.share_rounded, color: Colors.white, size: 18),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Share Score',
                                    style: GoogleFonts.nunito(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w900,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 2,
                          child: GestureDetector(
                            onTap: () {
                              Navigator.of(context).pushReplacement(
                                MaterialPageRoute(
                                  builder: (_) => const FakeNewsGameScreen(),
                                ),
                              );
                            },
                            child: Container(
                              height: 52,
                              decoration: BoxDecoration(
                                color: colors.card,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: colors.strokeLight, width: 1.8),
                                boxShadow: [
                                  BoxShadow(
                                    color: colors.ink.withValues(alpha: 0.06),
                                    blurRadius: 0,
                                    offset: const Offset(3, 3),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.refresh_rounded, color: colors.ink, size: 18),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Play Again',
                                    style: GoogleFonts.nunito(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w900,
                                      color: colors.ink,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),

                    // Breakdown Section Title
                    Row(
                      children: [
                        Text(
                          'EVIDENCE BREAKDOWN',
                          style: GoogleFonts.nunito(
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                            color: colors.muted,
                            letterSpacing: 1.0,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: colors.strokeLight,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '${r.score}/${r.total} SOLVED',
                            style: GoogleFonts.nunito(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: colors.ink,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Card Items Breakdown
                    AnimatedBuilder(
                      animation: _listController,
                      builder: (context, _) {
                        return Column(
                          children: List.generate(r.results.length, (i) {
                            final delay = i * 0.12;
                            final itemAnim = CurvedAnimation(
                              parent: _listController,
                              curve: Interval(
                                delay.clamp(0.0, 1.0),
                                (delay + 0.4).clamp(0.0, 1.0),
                                curve: Curves.easeOutCubic,
                              ),
                            );
                            return FadeTransition(
                              opacity: itemAnim,
                              child: SlideTransition(
                                position: Tween<Offset>(
                                  begin: const Offset(0, 0.2),
                                  end: Offset.zero,
                                ).animate(itemAnim),
                                child: _ResultCardItem(
                                  result: r.results[i],
                                  colors: colors,
                                  index: i + 1,
                                ),
                              ),
                            );
                          }),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
// SCORE HERO CARD
// ──────────────────────────────────────────────────────────────────────────────

class _ScoreHero extends StatelessWidget {
  const _ScoreHero({
    required this.result,
    required this.stats,
    required this.colors,
  });

  final GameResult result;
  final GameStats stats;
  final NezThemeExtension colors;

  @override
  Widget build(BuildContext context) {
    final isGreat = result.score >= 4;
    final isOk = result.score == 3;
    final scoreColor = isGreat
        ? _gameRealColor
        : isOk
            ? const Color(0xFFF39C12)
            : _gameFakeColor;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: colors.strokeLight, width: 2),
        boxShadow: [
          BoxShadow(
            color: colors.ink.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
          BoxShadow(
            color: colors.ink.withValues(alpha: 0.08),
            blurRadius: 0,
            offset: const Offset(5, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          // Rank Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: scoreColor.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: scoreColor.withValues(alpha: 0.5), width: 1.4),
            ),
            child: Text(
              result.rankTitle.toUpperCase(),
              style: GoogleFonts.nunito(
                fontSize: 11,
                fontWeight: FontWeight.w900,
                color: scoreColor,
                letterSpacing: 0.8,
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Big Score Display
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: '${result.score}',
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 58,
                    fontWeight: FontWeight.w700,
                    color: scoreColor,
                    height: 1.0,
                  ),
                ),
                TextSpan(
                  text: ' / ${result.total}',
                  style: GoogleFonts.nunito(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: colors.muted,
                    height: 1.8,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),

          Text(
            result.grade,
            style: GoogleFonts.nunito(
              fontSize: 17,
              fontWeight: FontWeight.w900,
              color: colors.ink,
            ),
          ),
          const SizedBox(height: 12),

          // Emoji Grid Pills
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: result.results.map((r) {
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: r.isCorrect ? _gameRealColor : _gameFakeColor,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(
                      color: (r.isCorrect ? _gameRealColor : _gameFakeColor)
                          .withValues(alpha: 0.3),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Center(
                  child: Icon(
                    r.isCorrect ? Icons.check_rounded : Icons.close_rounded,
                    color: Colors.white,
                    size: 16,
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),

          // Divider
          Container(height: 1, color: colors.strokeLight),
          const SizedBox(height: 14),

          // Stats Row: Accuracy & Streak
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _HeroStat(
                label: 'ACCURACY',
                value: '${result.accuracyPercent}%',
                colors: colors,
              ),
              Container(width: 1, height: 28, color: colors.strokeLight),
              _HeroStat(
                label: 'DAY STREAK',
                value: '🔥 ${stats.currentStreak}d',
                colors: colors,
              ),
              Container(width: 1, height: 28, color: colors.strokeLight),
              _HeroStat(
                label: 'BEST STREAK',
                value: '🏆 ${stats.bestStreak}d',
                colors: colors,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroStat extends StatelessWidget {
  const _HeroStat({
    required this.label,
    required this.value,
    required this.colors,
  });

  final String label;
  final String value;
  final NezThemeExtension colors;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: GoogleFonts.nunito(
            fontSize: 16,
            fontWeight: FontWeight.w900,
            color: colors.ink,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.nunito(
            fontSize: 9,
            fontWeight: FontWeight.w800,
            color: colors.muted,
            letterSpacing: 0.6,
          ),
        ),
      ],
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
// EVIDENCE RESULT CARD ITEM
// ──────────────────────────────────────────────────────────────────────────────

class _ResultCardItem extends StatelessWidget {
  const _ResultCardItem({
    required this.result,
    required this.colors,
    required this.index,
  });

  final CardResult result;
  final NezThemeExtension colors;
  final int index;

  @override
  Widget build(BuildContext context) {
    final isCorrect = result.isCorrect;
    final truthColor = result.card.isReal ? _gameRealColor : _gameFakeColor;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: colors.strokeLight, width: 1.6),
        boxShadow: [
          BoxShadow(
            color: colors.ink.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: isCorrect
                      ? _gameRealColor.withValues(alpha: 0.15)
                      : _gameFakeColor.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isCorrect ? _gameRealColor : _gameFakeColor,
                    width: 1.5,
                  ),
                ),
                child: Center(
                  child: Icon(
                    isCorrect ? Icons.check_rounded : Icons.close_rounded,
                    size: 16,
                    color: isCorrect ? _gameRealColor : _gameFakeColor,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: truthColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: truthColor.withValues(alpha: 0.5)),
                ),
                child: Text(
                  result.card.isReal ? 'VERIFIED REAL' : 'BUSTED FAKE',
                  style: GoogleFonts.nunito(
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    color: truthColor,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                'YOUR CALL: ${result.userAnsweredReal ? 'REAL' : 'FAKE'}',
                style: GoogleFonts.nunito(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: isCorrect ? _gameRealColor : _gameFakeColor,
                  letterSpacing: 0.4,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Headline
          Text(
            result.card.headline,
            style: GoogleFonts.playfairDisplay(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: colors.ink,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 10),

          // Source Disclosure
          Row(
            children: [
              Icon(Icons.newspaper_rounded, size: 13, color: colors.muted),
              const SizedBox(width: 6),
              Text(
                'Source: ${result.card.source}',
                style: GoogleFonts.nunito(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: colors.muted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Explanation Box
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: colors.canvas,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: colors.strokeLight, width: 1.2),
            ),
            child: Text(
              result.card.explanation,
              style: GoogleFonts.nunito(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: colors.ink.withValues(alpha: 0.85),
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
