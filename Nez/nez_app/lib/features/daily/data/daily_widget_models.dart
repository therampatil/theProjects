import 'package:flutter/material.dart';

enum WidgetCategory {
  essentials,
  education,
  technology,
  business,
  finance,
  sports,
  entertainment,
  health,
  knowledge,
  career,
  local,
  lifestyle,
}

extension WidgetCategoryExt on WidgetCategory {
  String get label {
    switch (this) {
      case WidgetCategory.essentials:
        return '⭐ Essentials';
      case WidgetCategory.education:
        return '🎓 Education';
      case WidgetCategory.technology:
        return '💻 Technology';
      case WidgetCategory.business:
        return '💼 Business';
      case WidgetCategory.finance:
        return '💵 Finance';
      case WidgetCategory.sports:
        return '🏏 Sports';
      case WidgetCategory.entertainment:
        return '🎬 Entertainment';
      case WidgetCategory.health:
        return '❤️ Health';
      case WidgetCategory.knowledge:
        return '🌍 Knowledge';
      case WidgetCategory.career:
        return '🎯 Career';
      case WidgetCategory.local:
        return '📍 Local';
      case WidgetCategory.lifestyle:
        return '🌤️ Lifestyle';
    }
  }

  IconData get icon {
    switch (this) {
      case WidgetCategory.essentials:
        return Icons.star_rounded;
      case WidgetCategory.education:
        return Icons.school_rounded;
      case WidgetCategory.technology:
        return Icons.computer_rounded;
      case WidgetCategory.business:
        return Icons.work_rounded;
      case WidgetCategory.finance:
        return Icons.account_balance_wallet_rounded;
      case WidgetCategory.sports:
        return Icons.sports_cricket_rounded;
      case WidgetCategory.entertainment:
        return Icons.movie_rounded;
      case WidgetCategory.health:
        return Icons.favorite_rounded;
      case WidgetCategory.knowledge:
        return Icons.public_rounded;
      case WidgetCategory.career:
        return Icons.track_changes_rounded;
      case WidgetCategory.local:
        return Icons.location_on_rounded;
      case WidgetCategory.lifestyle:
        return Icons.wb_sunny_rounded;
    }
  }
}

enum WidgetType {
  // Essentials
  weather,
  wishes,
  todayAgenda,
  quote,
  goodNews,
  topHeadlines,

  // Education
  upsc,
  govtExams,
  ssc,
  bankingExams,
  jee,
  neet,
  catMba,
  currentAffairs,
  dailyQuiz,
  learnToday,
  editorialAnalysis,

  // Technology
  ai,
  programming,
  cybersecurity,
  webDev,
  mobileDev,
  openSource,
  startups,
  spaceTech,
  gadgets,
  devOps,
  cloudComputing,

  // Business
  startupNews,
  fundingRounds,
  founderStories,
  businessNews,
  companies,
  productLaunches,
  businessIdeas,
  marketTrends,

  // Finance
  stockMarket,
  stockWatchlist,
  goldPrice,
  silverPrice,
  currencyRates,
  cryptoPrices,
  personalFinance,
  mutualFunds,
  rbiUpdates,
  inflationTracker,

  // Sports
  sportsCricket,
  badminton,
  tennis,
  olympics,
  kabaddi,
  formula1,
  esports,
  matchSchedule,
  liveScores,

  // Entertainment
  moviesOtt,
  movieRecommendations,
  music,
  tvShows,
  celebrities,
  podcasts,
  books,
  gaming,

  // Health
  fitness,
  nutrition,
  sleepTracker,
  mentalWellness,
  waterReminder,
  stepCounter,
  healthTips,

  // Knowledge
  didYouKnow,
  thisDayInHistory,
  scienceFacts,
  spaceFacts,
  psychology,
  philosophy,
  history,
  environment,
  geography,
  wordOfTheDay,

  // Career
  jobAlerts,
  internships,
  resumeTips,
  interviewPrep,
  codingChallenges,
  skillOfTheDay,
  certifications,
  hackathons,

  // Local
  traffic,
  metroUpdates,
  publicTransport,
  waterSupply,
  powerOutages,
  localEvents,
  govtNotices,
  nearbyPlaces,

  // Lifestyle
  travel,
  recipes,
  coffeeFacts,
  gardening,
  pets,
  photography,
  fashion,
}

class WidgetMeta {
  final WidgetType type;
  final String title;
  final String description;
  final IconData icon;
  final WidgetCategory category;
  final bool isImplemented;

  const WidgetMeta({
    required this.type,
    required this.title,
    required this.description,
    required this.icon,
    required this.category,
    this.isImplemented = false,
  });

  static const List<WidgetMeta> catalog = [
    // ⭐ ESSENTIALS
    WidgetMeta(
      type: WidgetType.weather,
      title: 'Weather & AQI',
      description: 'Live temperature, weather forecast, and air quality index.',
      icon: Icons.thermostat_outlined,
      isImplemented: true,
      category: WidgetCategory.essentials,
    ),
    WidgetMeta(
      type: WidgetType.topHeadlines,
      title: 'Top AI Headlines',
      description: 'Your personalized AI news dispatches and top stories.',
      icon: Icons.newspaper_rounded,
      isImplemented: false,
      category: WidgetCategory.essentials,
    ),
    WidgetMeta(
      type: WidgetType.wishes,
      title: 'Daily Wishes & Greetings',
      description: 'Time-of-day dynamic morning, afternoon, evening & night wishes.',
      icon: Icons.wb_sunny_outlined,
      isImplemented: true,
      category: WidgetCategory.essentials,
    ),
    WidgetMeta(
      type: WidgetType.todayAgenda,
      title: "Today's Agenda",
      description: 'Quick task checklist & focus goals for the day.',
      icon: Icons.checklist_rounded,
      category: WidgetCategory.essentials,
    ),
    WidgetMeta(
      type: WidgetType.quote,
      title: 'Daily Quote & Spark',
      description: 'Inspirational morning thoughts & daily wisdom.',
      icon: Icons.format_quote_rounded,
      isImplemented: true,
      category: WidgetCategory.essentials,
    ),
    WidgetMeta(
      type: WidgetType.goodNews,
      title: 'Good News Only',
      description: 'Uplifting, wholesome, and positive global stories.',
      icon: Icons.sentiment_very_satisfied_rounded,
      category: WidgetCategory.essentials,
    ),

    // 🎓 EDUCATION
    WidgetMeta(
      type: WidgetType.upsc,
      title: 'UPSC Civil Services',
      description: 'Daily GS topics, IAS notes, prelims pointers & syllabus breakdown.',
      icon: Icons.school_rounded,
      isImplemented: true,
      category: WidgetCategory.education,
    ),
    WidgetMeta(
      type: WidgetType.govtExams,
      title: 'Government Exams',
      description: 'Notifications and practice for state & central exams.',
      icon: Icons.account_balance_rounded,
      isImplemented: true,
      category: WidgetCategory.education,
    ),
    WidgetMeta(
      type: WidgetType.ssc,
      title: 'SSC CGL & CHSL Prep',
      description: 'Reasoning, Quant & English daily prep questions.',
      icon: Icons.assignment_turned_in_rounded,
      category: WidgetCategory.education,
    ),
    WidgetMeta(
      type: WidgetType.bankingExams,
      title: 'Banking Exams (IBPS/SBI)',
      description: 'Financial awareness, DI, and banking exam updates.',
      icon: Icons.savings_rounded,
      category: WidgetCategory.education,
    ),
    WidgetMeta(
      type: WidgetType.jee,
      title: 'JEE Main & Advanced',
      description: 'Physics, Chemistry & Math daily problem set.',
      icon: Icons.architecture_rounded,
      category: WidgetCategory.education,
    ),
    WidgetMeta(
      type: WidgetType.neet,
      title: 'NEET Medical Entrance',
      description: 'Biology, Botany & Zoology daily practice MCQs.',
      icon: Icons.medical_services_rounded,
      category: WidgetCategory.education,
    ),
    WidgetMeta(
      type: WidgetType.catMba,
      title: 'CAT & MBA Entrance',
      description: 'VARC passages, DILR puzzles & Quant practice.',
      icon: Icons.analytics_rounded,
      category: WidgetCategory.education,
    ),
    WidgetMeta(
      type: WidgetType.currentAffairs,
      title: 'Current Affairs Daily',
      description: 'Daily national & international news summaries for exams.',
      icon: Icons.menu_book_rounded,
      isImplemented: true,
      category: WidgetCategory.education,
    ),
    WidgetMeta(
      type: WidgetType.dailyQuiz,
      title: 'Daily General Quiz',
      description: 'Test your knowledge with 5 quick daily questions.',
      icon: Icons.help_outline_rounded,
      isImplemented: true,
      category: WidgetCategory.education,
    ),
    WidgetMeta(
      type: WidgetType.learnToday,
      title: 'Learn Today / Science',
      description: 'Did You Know? cards & daily scientific discoveries.',
      icon: Icons.lightbulb_outline_rounded,
      isImplemented: true,
      category: WidgetCategory.education,
    ),
    WidgetMeta(
      type: WidgetType.editorialAnalysis,
      title: 'Editorial Analysis',
      description: 'Deep-dive analytical breakdowns of major newspaper op-eds.',
      icon: Icons.article_rounded,
      category: WidgetCategory.education,
    ),

    // 💻 TECHNOLOGY
    WidgetMeta(
      type: WidgetType.ai,
      title: 'Artificial Intelligence',
      description: 'LLM developments, OpenAI, Claude & AI tools.',
      icon: Icons.smart_toy_rounded,
      category: WidgetCategory.technology,
    ),
    WidgetMeta(
      type: WidgetType.programming,
      title: 'Programming & Dev',
      description: 'Language updates, algorithm tips & coding best practices.',
      icon: Icons.code_rounded,
      category: WidgetCategory.technology,
    ),
    WidgetMeta(
      type: WidgetType.cybersecurity,
      title: 'Cybersecurity',
      description: 'Security breaches, zero-days & threat intelligence.',
      icon: Icons.security_rounded,
      category: WidgetCategory.technology,
    ),
    WidgetMeta(
      type: WidgetType.webDev,
      title: 'Web Development',
      description: 'Frontend, React, Next.js, and CSS trends.',
      icon: Icons.web_rounded,
      category: WidgetCategory.technology,
    ),
    WidgetMeta(
      type: WidgetType.mobileDev,
      title: 'Mobile Apps & Flutter',
      description: 'iOS, Android & cross-platform framework news.',
      icon: Icons.phone_android_rounded,
      category: WidgetCategory.technology,
    ),
    WidgetMeta(
      type: WidgetType.openSource,
      title: 'Open Source Trends',
      description: 'Trending GitHub repositories & open-source projects.',
      icon: Icons.folder_special_rounded,
      category: WidgetCategory.technology,
    ),
    WidgetMeta(
      type: WidgetType.spaceTech,
      title: 'Space & Astronomy Tech',
      description: 'ISRO, NASA, SpaceX launches and universe discoveries.',
      icon: Icons.rocket_rounded,
      isImplemented: true,
      category: WidgetCategory.technology,
    ),
    WidgetMeta(
      type: WidgetType.gadgets,
      title: 'Gadgets & Hardware',
      description: 'Smartphones, laptops, wearables & tech reviews.',
      icon: Icons.devices_rounded,
      category: WidgetCategory.technology,
    ),
    WidgetMeta(
      type: WidgetType.devOps,
      title: 'DevOps & Cloud',
      description: 'Docker, Kubernetes, AWS & infrastructure updates.',
      icon: Icons.cloud_done_rounded,
      category: WidgetCategory.technology,
    ),

    // 💼 BUSINESS
    WidgetMeta(
      type: WidgetType.startups,
      title: 'Startups & Funding',
      description: 'Venture capital deals, Indian startups & founder stories.',
      icon: Icons.rocket_launch_rounded,
      isImplemented: true,
      category: WidgetCategory.business,
    ),
    WidgetMeta(
      type: WidgetType.fundingRounds,
      title: 'Venture Capital & Deals',
      description: 'Seed, Series A/B/C & unicorn funding tracker.',
      icon: Icons.monetization_on_rounded,
      isImplemented: true,
      category: WidgetCategory.business,
    ),
    WidgetMeta(
      type: WidgetType.founderStories,
      title: 'Founder Stories',
      description: 'Lessons, journeys, and failures of successful founders.',
      icon: Icons.person_pin_rounded,
      isImplemented: true,
      category: WidgetCategory.business,
    ),
    WidgetMeta(
      type: WidgetType.businessNews,
      title: 'Corporate Business News',
      description: 'Mergers, acquisitions, earnings reports & strategy.',
      icon: Icons.business_center_rounded,
      category: WidgetCategory.business,
    ),
    WidgetMeta(
      type: WidgetType.productLaunches,
      title: 'Product Launches',
      description: 'New product announcements & Product Hunt trends.',
      icon: Icons.new_releases_rounded,
      category: WidgetCategory.business,
    ),
    WidgetMeta(
      type: WidgetType.businessIdeas,
      title: 'Micro Business Ideas',
      description: 'SaaS ideas, side hustles, and emerging market niches.',
      icon: Icons.tips_and_updates_rounded,
      category: WidgetCategory.business,
    ),

    // 💵 FINANCE
    WidgetMeta(
      type: WidgetType.stockMarket,
      title: 'Stock Market Tickers',
      description: 'NIFTY 50, SENSEX, Gold/Silver prices, and market updates.',
      icon: Icons.trending_up_rounded,
      isImplemented: true,
      category: WidgetCategory.finance,
    ),
    WidgetMeta(
      type: WidgetType.stockWatchlist,
      title: 'My Stock Watchlist',
      description: 'Track price movements of your favorite equities.',
      icon: Icons.show_chart_rounded,
      isImplemented: true,
      category: WidgetCategory.finance,
    ),
    WidgetMeta(
      type: WidgetType.goldPrice,
      title: 'Gold Rates',
      description: 'Daily 24K gold bullion rates across major Indian cities.',
      icon: Icons.circle_rounded,
      isImplemented: true,
      category: WidgetCategory.finance,
    ),
    WidgetMeta(
      type: WidgetType.silverPrice,
      title: 'Silver Rates',
      description: 'Daily silver bullion spot rates across major Indian cities.',
      icon: Icons.monetization_on_outlined,
      isImplemented: true,
      category: WidgetCategory.finance,
    ),
    WidgetMeta(
      type: WidgetType.cryptoPrices,
      title: 'Crypto Prices',
      description: 'Bitcoin, Ethereum & top altcoin price updates.',
      icon: Icons.currency_bitcoin_rounded,
      isImplemented: true,
      category: WidgetCategory.finance,
    ),
    WidgetMeta(
      type: WidgetType.personalFinance,
      title: 'Personal Finance Tips',
      description: 'Tax savings, SIPs, emergency funds & money habits.',
      icon: Icons.account_balance_wallet_rounded,
      category: WidgetCategory.finance,
    ),
    WidgetMeta(
      type: WidgetType.mutualFunds,
      title: 'Mutual Funds & SIPs',
      description: 'Top-performing NAVs & equity mutual fund trends.',
      icon: Icons.pie_chart_rounded,
      category: WidgetCategory.finance,
    ),

    // 🏏 SPORTS
    WidgetMeta(
      type: WidgetType.sportsCricket,
      title: 'Cricket & Match Scores',
      description: 'Match scores, IPL/T20 updates & tournament highlights.',
      icon: Icons.sports_cricket_rounded,
      isImplemented: true,
      category: WidgetCategory.sports,
    ),
    WidgetMeta(
      type: WidgetType.liveScores,
      title: 'Live Sports Scores',
      description: 'Real-time scores for ongoing cricket and football matches.',
      icon: Icons.scoreboard_rounded,
      isImplemented: true,
      category: WidgetCategory.sports,
    ),

    WidgetMeta(
      type: WidgetType.badminton,
      title: 'Badminton & BWF',
      description: 'Indian badminton players, BWF World Tour scores.',
      icon: Icons.sports_tennis_rounded,
      category: WidgetCategory.sports,
    ),
    WidgetMeta(
      type: WidgetType.formula1,
      title: 'Formula 1 Racing',
      description: 'Grand Prix standings, race results & constructor points.',
      icon: Icons.directions_car_filled_rounded,
      category: WidgetCategory.sports,
    ),
    WidgetMeta(
      type: WidgetType.esports,
      title: 'Esports & Gaming',
      description: 'BGMI, Valorant, Counter-Strike tournament results.',
      icon: Icons.sports_esports_rounded,
      category: WidgetCategory.sports,
    ),

    // 🎬 ENTERTAINMENT
    WidgetMeta(
      type: WidgetType.moviesOtt,
      title: 'Movies & OTT Releases',
      description: 'Trending cinema, Netflix/Prime releases & reviews.',
      icon: Icons.movie_outlined,
      isImplemented: true,
      category: WidgetCategory.entertainment,
    ),
    WidgetMeta(
      type: WidgetType.movieRecommendations,
      title: 'Movie Recommendations',
      description: 'Curated cinema picks and must-watch streaming titles.',
      icon: Icons.recommend_rounded,
      isImplemented: true,
      category: WidgetCategory.entertainment,
    ),
    WidgetMeta(
      type: WidgetType.podcasts,
      title: 'Top Podcast Episodes',
      description: 'Recommended tech, business, and storytelling podcasts.',
      icon: Icons.podcasts_rounded,
      category: WidgetCategory.entertainment,
    ),
    WidgetMeta(
      type: WidgetType.books,
      title: 'Book Recommendations',
      description: 'Non-fiction, self-help, and fiction book summaries.',
      icon: Icons.menu_book_rounded,
      category: WidgetCategory.entertainment,
    ),
    WidgetMeta(
      type: WidgetType.gaming,
      title: 'Video Games & Trailers',
      description: 'PlayStation, Xbox, PC game launches & reviews.',
      icon: Icons.gamepad_rounded,
      category: WidgetCategory.entertainment,
    ),

    // ❤️ HEALTH
    WidgetMeta(
      type: WidgetType.fitness,
      title: 'Fitness & Workout Routines',
      description: 'Home workouts, gym routines & exercise science.',
      icon: Icons.fitness_center_rounded,
      category: WidgetCategory.health,
    ),
    WidgetMeta(
      type: WidgetType.nutrition,
      title: 'Nutrition & Diet',
      description: 'Healthy recipes, macro tracking & superfood guides.',
      icon: Icons.restaurant_rounded,
      category: WidgetCategory.health,
    ),
    WidgetMeta(
      type: WidgetType.mentalWellness,
      title: 'Mental Wellness & Calm',
      description: 'Mindfulness tips, meditation & stress reduction.',
      icon: Icons.spa_rounded,
      category: WidgetCategory.health,
    ),
    WidgetMeta(
      type: WidgetType.healthTips,
      title: 'Daily Health Tips',
      description: 'Doctor-backed tips for posture, eye strain & energy.',
      icon: Icons.health_and_safety_rounded,
      category: WidgetCategory.health,
    ),

    // 🌍 KNOWLEDGE
    WidgetMeta(
      type: WidgetType.didYouKnow,
      title: 'Did You Know?',
      description: 'Curious, mind-bending trivia facts about the world.',
      icon: Icons.help_center_rounded,
      isImplemented: true,
      category: WidgetCategory.knowledge,
    ),
    WidgetMeta(
      type: WidgetType.scienceFacts,
      title: 'Science Discoveries & Facts',
      description: 'Latest breakthroughs in physics, biology, and chemistry.',
      icon: Icons.biotech_rounded,
      isImplemented: true,
      category: WidgetCategory.knowledge,
    ),
    WidgetMeta(
      type: WidgetType.thisDayInHistory,
      title: 'This Day in History',
      description: 'Historical events that happened on today\'s date.',
      icon: Icons.history_edu_rounded,
      category: WidgetCategory.knowledge,
    ),
    WidgetMeta(
      type: WidgetType.psychology,
      title: 'Psychology Facts',
      description: 'Cognitive biases, human behavior & brain science.',
      icon: Icons.psychology_rounded,
      category: WidgetCategory.knowledge,
    ),
    WidgetMeta(
      type: WidgetType.wordOfTheDay,
      title: 'Word of the Day',
      description: 'Expand your vocabulary with daily definitions & usage.',
      icon: Icons.spellcheck_rounded,
      category: WidgetCategory.knowledge,
    ),

    // 🎯 CAREER
    WidgetMeta(
      type: WidgetType.jobAlerts,
      title: 'Jobs & Hiring Alerts',
      description: 'Tech hiring, govt vacancies & career opportunities.',
      icon: Icons.work_outline_rounded,
      isImplemented: true,
      category: WidgetCategory.career,
    ),
    WidgetMeta(
      type: WidgetType.internships,
      title: 'Internships Tracker',
      description: 'Paid internships for students & fresh graduates.',
      icon: Icons.badge_rounded,
      isImplemented: true,
      category: WidgetCategory.career,
    ),
    WidgetMeta(
      type: WidgetType.interviewPrep,
      title: 'Interview Prep Questions',
      description: 'System design, HR, and coding interview practice.',
      icon: Icons.question_answer_rounded,
      category: WidgetCategory.career,
    ),
    WidgetMeta(
      type: WidgetType.hackathons,
      title: 'Hackathons & Competitions',
      description: 'Upcoming developer hackathons & prize pools.',
      icon: Icons.emoji_events_rounded,
      category: WidgetCategory.career,
    ),

    // 📍 LOCAL
    WidgetMeta(
      type: WidgetType.traffic,
      title: 'Traffic & Metro Alerts',
      description: 'Local traffic advisories & metro route updates.',
      icon: Icons.traffic_rounded,
      category: WidgetCategory.local,
    ),
    WidgetMeta(
      type: WidgetType.localEvents,
      title: 'Local Events & Festivals',
      description: 'Concerts, art expos, and cultural events nearby.',
      icon: Icons.event_rounded,
      category: WidgetCategory.local,
    ),

    // 🌤️ LIFESTYLE
    WidgetMeta(
      type: WidgetType.travel,
      title: 'Travel & Gateways',
      description: 'Weekend trip guides, flight deals & bucket list spots.',
      icon: Icons.flight_takeoff_rounded,
      category: WidgetCategory.lifestyle,
    ),
    WidgetMeta(
      type: WidgetType.recipes,
      title: 'Quick Recipes',
      description: '15-minute healthy meals & coffee brew tips.',
      icon: Icons.local_cafe_rounded,
      category: WidgetCategory.lifestyle,
    ),
  ];

  static WidgetMeta find(WidgetType type) {
    return catalog.firstWhere(
      (w) => w.type == type,
      orElse: () => catalog.first,
    );
  }
}

class DashboardWidget {
  final String id;
  final WidgetType type;
  final String title;
  final bool isEnabled;
  final int order;
  final Map<String, dynamic> settings;

  DashboardWidget({
    required this.id,
    required this.type,
    required this.title,
    this.isEnabled = true,
    required this.order,
    this.settings = const {},
  });

  DashboardWidget copyWith({
    String? title,
    bool? isEnabled,
    int? order,
    Map<String, dynamic>? settings,
  }) {
    return DashboardWidget(
      id: id,
      type: type,
      title: title ?? this.title,
      isEnabled: isEnabled ?? this.isEnabled,
      order: order ?? this.order,
      settings: settings ?? this.settings,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.name,
      'title': title,
      'isEnabled': isEnabled,
      'order': order,
      'settings': settings,
    };
  }

  factory DashboardWidget.fromJson(Map<String, dynamic> json) {
    final typeName = json['type'] as String? ?? 'topHeadlines';
    final type = WidgetType.values.firstWhere(
      (e) => e.name == typeName,
      orElse: () => WidgetType.topHeadlines,
    );

    return DashboardWidget(
      id: json['id'] as String? ?? 'widget_${DateTime.now().millisecondsSinceEpoch}',
      type: type,
      title: json['title'] as String? ?? WidgetMeta.find(type).title,
      isEnabled: json['isEnabled'] as bool? ?? true,
      order: json['order'] as int? ?? 0,
      settings: Map<String, dynamic>.from(json['settings'] as Map? ?? {}),
    );
  }
}
