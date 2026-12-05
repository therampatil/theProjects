import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../shared/services/api_client.dart';
import 'fake_news_game_model.dart';

// ──────────────────────────────────────────────────────────────────────────────
// FAKE NEWS GAME PROVIDER
// ──────────────────────────────────────────────────────────────────────────────

/// Fetches daily game cards. Tries backend first; falls back to curated
/// local seed data so the game always works even offline.
final fakeNewsGameProvider = FutureProvider<List<GameCard>>((ref) async {
  try {
    final client = ref.read(apiClientProvider).client;
    final response = await client.get('/game/daily');
    final list = response.data as List<dynamic>;
    final cards = list
        .map((e) => GameCard.fromJson(e as Map<String, dynamic>))
        .toList();
    if (cards.length >= 4) {
      // Shuffle and take 5 for the game session
      cards.shuffle(Random());
      return cards.take(5).toList();
    }
  } catch (_) {
    // Backend endpoint not yet deployed → use curated seed
  }
  return _buildSeedCards();
});

/// Curated, hand-crafted seed cards — a mix of real + fake that are
/// plausible enough to be tricky. Refreshed every time the game loads.
List<GameCard> _buildSeedCards() {
  final allCards = <GameCard>[
    // ── REAL ──────────────────────────────────────────────────────────────
    const GameCard(
      id: 1,
      headline:
          'ISRO successfully docks two spacecraft in orbit for the first time in Indian space history',
      isReal: true,
      category: 'Science',
      source: 'ISRO Press Release',
      explanation:
          'This is REAL! ISRO\'s SpaDeX mission achieved the first-ever space docking by India in January 2025, making India the 4th country to master this technology after the US, Russia, and China.',
    ),
    const GameCard(
      id: 2,
      headline:
          'OpenAI launches GPT-5, capable of passing the bar exam with 90% accuracy',
      isReal: false,
      category: 'Technology',
      source: 'Nez AI',
      explanation:
          'This is FAKE! While GPT-4 did pass the bar exam, "GPT-5" with these specific claims was never officially announced. AI companies often get faked headlines like this — always check the official source!',
    ),
    const GameCard(
      id: 3,
      headline:
          'Zepto becomes the fastest Indian startup to reach 1 billion dollars in revenue run rate',
      isReal: true,
      category: 'Business',
      source: 'Economic Times',
      explanation:
          'This is REAL! Zepto achieved this milestone in 2024, cementing quick commerce as India\'s fastest-growing retail segment. The startup was founded by two IIT graduates who dropped out of Stanford.',
    ),
    const GameCard(
      id: 4,
      headline:
          'India\'s government announces all private schools must teach coding from Class 1 starting 2025',
      isReal: false,
      category: 'Education',
      source: 'Nez AI',
      explanation:
          'This is FAKE! While NEP 2020 does emphasize coding and computational thinking, no mandatory Class 1 coding rule was announced for private schools. Watch out for policy headlines that sound too sweeping!',
    ),
    const GameCard(
      id: 5,
      headline:
          'Reliance Jio announces free 5G for students with a valid college ID until 2026',
      isReal: false,
      category: 'Technology',
      source: 'Nez AI',
      explanation:
          'This is FAKE! Jio has no such student-specific free 5G scheme. This style of headline spreads virally on WhatsApp. When companies launch big freebies, they announce on their official channels.',
    ),
    const GameCard(
      id: 6,
      headline:
          'India overtakes Japan to become the world\'s fourth-largest economy in 2025',
      isReal: true,
      category: 'Economy',
      source: 'IMF Report',
      explanation:
          'This is REAL! India surpassed Japan by nominal GDP in 2025, becoming the world\'s 4th largest economy. India is projected to hit the 3rd spot by 2027, overtaking Germany.',
    ),
    const GameCard(
      id: 7,
      headline:
          'Bengaluru startup creates AI that can replace CA exams with a 3-week online course',
      isReal: false,
      category: 'Education',
      source: 'Nez AI',
      explanation:
          'This is FAKE! No startup has created or been approved to replace ICAI\'s CA qualification with a short course. Headlines that "disrupt" established professional certifications almost always turn out to be exaggerated.',
    ),
    const GameCard(
      id: 8,
      headline:
          'Netflix India orders a sequel to Sacred Games after a 5-year hiatus',
      isReal: false,
      category: 'Entertainment',
      source: 'Nez AI',
      explanation:
          'This is FAKE! Netflix officially confirmed there are no plans for Sacred Games Season 3 or a sequel. Entertainment fake news spreads fast — always check Netflix\'s newsroom directly.',
    ),
    const GameCard(
      id: 9,
      headline:
          'Supreme Court rules that WhatsApp chats are admissible as evidence in court proceedings',
      isReal: true,
      category: 'Legal',
      source: 'Live Law',
      explanation:
          'This is REAL! Indian courts have repeatedly ruled that WhatsApp messages and other digital communications are admissible as evidence. This has serious implications for what you say in chats.',
    ),
    const GameCard(
      id: 10,
      headline:
          'IIT Bombay launches a one-year MBA program at a fee of just ₹2 lakhs',
      isReal: false,
      category: 'Education',
      source: 'Nez AI',
      explanation:
          'This is FAKE! IIT Bombay does not offer a standalone 1-year MBA. Its flagship SJMSOM program costs significantly more. Anything that sounds too good to be true in education usually is.',
    ),
    const GameCard(
      id: 11,
      headline:
          'Virat Kohli announces retirement from T20 International cricket after the 2024 World Cup win',
      isReal: true,
      category: 'Sports',
      source: 'BCCI',
      explanation:
          'This is REAL! Virat Kohli retired from T20 International cricket on June 29, 2024, right after winning the ICC T20 World Cup in the West Indies — the perfect exit on a high.',
    ),
    const GameCard(
      id: 12,
      headline:
          'India bans TikTok permanently; government launches its own short-video app called "BharatReel"',
      isReal: false,
      category: 'Technology',
      source: 'Nez AI',
      explanation:
          'This is FAKE! While India did ban TikTok in 2020, no government app called "BharatReel" was launched. Mix real events (TikTok ban) with fake follow-ups — a classic misinformation technique.',
    ),
  ];

  // Pick 3 real + 2 fake (or vary it) for a balanced game
  final realCards = allCards.where((c) => c.isReal).toList()..shuffle(Random());
  final fakeCards = allCards.where((c) => !c.isReal).toList()..shuffle(Random());

  final selected = [...realCards.take(3), ...fakeCards.take(2)];
  selected.shuffle(Random());
  return selected;
}

// ──────────────────────────────────────────────────────────────────────────────
// GAME STATS & STREAK PROVIDER
// ──────────────────────────────────────────────────────────────────────────────

class GameStatsNotifier extends StateNotifier<GameStats> {
  GameStatsNotifier() : super(const GameStats()) {
    _load();
  }

  static const _kCurrentStreak = 'nez_game_current_streak';
  static const _kBestStreak = 'nez_game_best_streak';
  static const _kTotalPlayed = 'nez_game_total_played';
  static const _kTotalCorrect = 'nez_game_total_correct';
  static const _kTotalQuestions = 'nez_game_total_questions';
  static const _kLastDate = 'nez_game_last_date';

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final currentStreak = prefs.getInt(_kCurrentStreak) ?? 0;
      final bestStreak = prefs.getInt(_kBestStreak) ?? 0;
      final totalPlayed = prefs.getInt(_kTotalPlayed) ?? 0;
      final totalCorrect = prefs.getInt(_kTotalCorrect) ?? 0;
      final totalQuestions = prefs.getInt(_kTotalQuestions) ?? 0;
      final lastDate = prefs.getString(_kLastDate);

      int verifiedStreak = currentStreak;
      if (lastDate != null && verifiedStreak > 0) {
        final last = DateTime.tryParse(lastDate);
        if (last != null) {
          final now = DateTime.now();
          final diffDays = DateTime(now.year, now.month, now.day)
              .difference(DateTime(last.year, last.month, last.day))
              .inDays;
          if (diffDays > 1) {
            verifiedStreak = 0; // Missed a day
          }
        }
      }

      state = GameStats(
        currentStreak: verifiedStreak,
        bestStreak: bestStreak,
        totalGamesPlayed: totalPlayed,
        totalCorrectAnswers: totalCorrect,
        totalQuestionsAnswered: totalQuestions,
        lastPlayedDate: lastDate,
      );
    } catch (_) {}
  }

  Future<void> recordGameCompletion(GameResult result) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final now = DateTime.now();
      final todayStr =
          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

      int newStreak = state.currentStreak;
      if (state.lastPlayedDate == null) {
        newStreak = 1;
      } else if (state.lastPlayedDate == todayStr) {
        // Same day play: maintain streak
      } else {
        final last = DateTime.tryParse(state.lastPlayedDate!);
        if (last != null) {
          final diffDays = DateTime(now.year, now.month, now.day)
              .difference(DateTime(last.year, last.month, last.day))
              .inDays;
          if (diffDays == 1) {
            newStreak += 1;
          } else {
            newStreak = 1;
          }
        } else {
          newStreak = 1;
        }
      }

      final newBest = max(state.bestStreak, newStreak);
      final newTotalPlayed = state.totalGamesPlayed + 1;
      final newTotalCorrect = state.totalCorrectAnswers + result.score;
      final newTotalQuestions = state.totalQuestionsAnswered + result.total;

      await prefs.setInt(_kCurrentStreak, newStreak);
      await prefs.setInt(_kBestStreak, newBest);
      await prefs.setInt(_kTotalPlayed, newTotalPlayed);
      await prefs.setInt(_kTotalCorrect, newTotalCorrect);
      await prefs.setInt(_kTotalQuestions, newTotalQuestions);
      await prefs.setString(_kLastDate, todayStr);

      state = GameStats(
        currentStreak: newStreak,
        bestStreak: newBest,
        totalGamesPlayed: newTotalPlayed,
        totalCorrectAnswers: newTotalCorrect,
        totalQuestionsAnswered: newTotalQuestions,
        lastPlayedDate: todayStr,
      );
    } catch (_) {}
  }
}

final gameStatsProvider =
    StateNotifierProvider<GameStatsNotifier, GameStats>((ref) {
  return GameStatsNotifier();
});

