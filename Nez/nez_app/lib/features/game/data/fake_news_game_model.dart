/// A single card in the "Real or Fake?" daily game.
class GameCard {
  const GameCard({
    required this.headline,
    required this.isReal,
    required this.category,
    required this.source,
    required this.explanation,
    required this.id,
  });

  final int id;
  final String headline;

  /// True = this is a real, verified news headline.
  final bool isReal;

  final String category;

  /// For real cards: the actual publisher. For fake: 'Nez AI'.
  final String source;

  /// Shown on the result screen: why it was real or fake.
  final String explanation;

  factory GameCard.fromJson(Map<String, dynamic> json) {
    return GameCard(
      id: (json['id'] as num?)?.toInt() ?? 0,
      headline: (json['headline'] ?? json['title'] ?? '') as String,
      isReal: (json['is_real'] ?? json['isReal'] ?? false) as bool,
      category: (json['category'] ?? 'News') as String,
      source: (json['source'] ?? '') as String,
      explanation: (json['explanation'] ?? '') as String,
    );
  }
}

/// Result of a single card swipe.
class CardResult {
  const CardResult({
    required this.card,
    required this.userAnsweredReal,
  });

  final GameCard card;
  final bool userAnsweredReal;

  bool get isCorrect => userAnsweredReal == card.isReal;
}

/// Final result of a completed game session.
class GameResult {
  const GameResult({
    required this.cards,
    required this.results,
    required this.completedAt,
  });

  final List<GameCard> cards;
  final List<CardResult> results;
  final DateTime completedAt;

  int get score => results.where((r) => r.isCorrect).length;
  int get total => results.length;

  String get grade {
    final ratio = score / total;
    if (ratio == 1.0) return 'Perfect Detective 🕵️';
    if (ratio >= 0.8) return 'Sharp Mind 🔥';
    if (ratio >= 0.6) return 'Getting There 💡';
    if (ratio >= 0.4) return 'Keep Practicing 📰';
    return 'Rookie Reader 😅';
  }

  String get gradeEmoji {
    final ratio = total == 0 ? 0.0 : score / total;
    if (ratio == 1.0) return '🏆';
    if (ratio >= 0.8) return '🔥';
    if (ratio >= 0.6) return '💡';
    return '😅';
  }

  String get rankTitle {
    final ratio = total == 0 ? 0.0 : score / total;
    if (ratio == 1.0) return 'Chief Fact-Checker 🏆';
    if (ratio >= 0.8) return 'Senior Detective 🔥';
    if (ratio >= 0.6) return 'Sharp Investigator 💡';
    if (ratio >= 0.4) return 'Field Reporter 📰';
    return 'Rookie Reader 😅';
  }

  int get accuracyPercent =>
      total == 0 ? 0 : ((score / total) * 100).round();

  String get emojiGrid =>
      results.map((r) => r.isCorrect ? '🟩' : '🟥').join();
}

/// Persistent stats for the fake news game.
class GameStats {
  const GameStats({
    this.currentStreak = 0,
    this.bestStreak = 0,
    this.totalGamesPlayed = 0,
    this.totalCorrectAnswers = 0,
    this.totalQuestionsAnswered = 0,
    this.lastPlayedDate,
  });

  final int currentStreak;
  final int bestStreak;
  final int totalGamesPlayed;
  final int totalCorrectAnswers;
  final int totalQuestionsAnswered;
  final String? lastPlayedDate;

  int get accuracyPercent => totalQuestionsAnswered == 0
      ? 0
      : ((totalCorrectAnswers / totalQuestionsAnswered) * 100).round();

  bool get playedToday {
    if (lastPlayedDate == null) return false;
    final now = DateTime.now();
    final today =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    return lastPlayedDate == today;
  }
}

