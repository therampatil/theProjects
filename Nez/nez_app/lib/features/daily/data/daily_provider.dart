import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import '../../../shared/services/api_client.dart';
import '../../../shared/services/api_routes.dart';
import 'daily_models.dart';
import 'daily_widget_models.dart';
import 'daily_widget_provider.dart';

final dailyEditionProvider = FutureProvider.autoDispose<DailyEdition>((ref) async {
  ref.keepAlive();
  final client = ref.read(apiClientProvider).client;
  final response = await client.get(ApiRoutes.dailyEdition);
  return DailyEdition.fromJson(response.data as Map<String, dynamic>);
});

Map<String, dynamic>? _cachedWidgetsContent;

final allWidgetsContentProvider = FutureProvider.autoDispose<Map<String, dynamic>>((ref) async {
  ref.keepAlive();
  final client = ref.read(apiClientProvider).client;
  Map<String, dynamic> queryParams = {};
  
  // Extract city setting if weather widget is active
  final activeWidgets = ref.watch(dashboardWidgetProvider);
  String? selectedCity;
  try {
    final weatherWidget = activeWidgets.firstWhere((w) => w.type == WidgetType.weather);
    if (weatherWidget.settings.containsKey('city') &&
        (weatherWidget.settings['city'] as String?)?.trim().isNotEmpty == true) {
      selectedCity = (weatherWidget.settings['city'] as String).trim();
      queryParams['city'] = selectedCity;
    }
  } catch (_) {}

  // ONLY query GPS coordinates if NO specific city was selected by the user
  if (selectedCity == null) {
    try {
      final isEnabled = await Geolocator.isLocationServiceEnabled().timeout(
        const Duration(milliseconds: 200),
        onTimeout: () => false,
      );
      if (isEnabled) {
        final permission = await Geolocator.checkPermission().timeout(
          const Duration(milliseconds: 200),
          onTimeout: () => LocationPermission.denied,
        );
        if (permission == LocationPermission.whileInUse || permission == LocationPermission.always) {
          final position = await Geolocator.getLastKnownPosition().timeout(
            const Duration(milliseconds: 300),
            onTimeout: () => null,
          );
          if (position != null) {
            queryParams['lat'] = position.latitude;
            queryParams['lon'] = position.longitude;
          }
        }
      }
    } catch (_) {}
  }


  try {
    final response = await client.get(
      ApiRoutes.dailyWidgetsAll, 
      queryParameters: queryParams.isNotEmpty ? queryParams : null,
    );
    final data = response.data as Map<String, dynamic>;
    _cachedWidgetsContent = data;
    return data;
  } catch (e) {
    if (_cachedWidgetsContent != null) {
      return _cachedWidgetsContent!;
    }
    return _buildDefaultWidgetsContent();
  }
});

final dailyTopicsProvider = FutureProvider.autoDispose<List<DailyTopic>>((ref) async {
  final client = ref.read(apiClientProvider).client;
  final response = await client.get(ApiRoutes.dailyTopics);
  final list = response.data as List<dynamic>;
  return list.map((e) => DailyTopic.fromJson(e as Map<String, dynamic>)).toList();
});

Future<void> updateDailyTopics(WidgetRef ref, List<String> topics) async {
  final client = ref.read(apiClientProvider).client;
  await client.put(ApiRoutes.dailyTopics, data: {'topics': topics});
  ref.invalidate(dailyEditionProvider);
}

Future<void> refreshDailyEdition(WidgetRef ref) async {
  final client = ref.read(apiClientProvider).client;
  await client.post(ApiRoutes.dailyRefresh);
  ref.invalidate(dailyEditionProvider);
  ref.invalidate(allWidgetsContentProvider);
}

Map<String, dynamic> _buildDefaultWidgetsContent() {
  return {
    "weather": {
      "temperature": "28°C",
      "condition": "Sunny & Clear",
      "high_low": "H: 32° L: 22°",
      "city": "New Delhi",
      "aqi": 95,
      "aqi_status": "Moderate",
      "pollutant": "PM2.5 primary",
    },
    "markets": {
      "tickers": [
        {"symbol": "NIFTY 50", "value": "24,850.30", "change_pct": "+0.65%", "is_positive": true},
        {"symbol": "SENSEX", "value": "81,520.10", "change_pct": "+0.52%", "is_positive": true},
        {"symbol": "BANK NIFTY", "value": "51,240.80", "change_pct": "-0.18%", "is_positive": false},
      ]
    },
    "startups": {
      "deals": [
        {"company": "Zepto", "round": "Series F", "amount": "\$340M", "investor": "StepStone Group"},
        {"company": "Krutrim AI", "round": "Series A", "amount": "\$50M", "investor": "Matrix Partners"},
      ]
    },
    "upsc_quiz": {
      "question": "Which Indian state recently launched the 'Green Energy Corridor II' project for renewable energy integration?",
      "options": [
        {"label": "A) Gujarat", "is_correct": false},
        {"label": "B) Tamil Nadu", "is_correct": false},
        {"label": "C) Rajasthan", "is_correct": true},
        {"label": "D) Maharashtra", "is_correct": false},
      ],
      "explanation": "Rajasthan initiated the Green Energy Corridor Phase II project for grid integration of 20GW renewable power."
    },
    "daily_quiz": {
      "questions": [
        {
          "category": "CURRENT AFFAIRS",
          "question": "Which Indian state recently launched the Green Energy Corridor Phase II project for grid integration of renewable energy?",
          "options": [
            {"label": "A) Gujarat", "is_correct": false},
            {"label": "B) Tamil Nadu", "is_correct": false},
            {"label": "C) Rajasthan", "is_correct": true},
            {"label": "D) Maharashtra", "is_correct": false},
          ],
          "explanation": "Rajasthan initiated the Green Energy Corridor Phase II project to evacuate 13 GW of renewable power into the national grid."
        },
        {
          "category": "SCIENCE & ASTRONOMY",
          "question": "Which space agency developed the James Webb Space Telescope (JWST) in primary partnership with ESA and CSA?",
          "options": [
            {"label": "A) ISRO", "is_correct": false},
            {"label": "B) NASA", "is_correct": true},
            {"label": "C) Roscosmos", "is_correct": false},
            {"label": "D) JAXA", "is_correct": false},
          ],
          "explanation": "NASA led JWST development as its flagship astrophysics observatory alongside European and Canadian space agencies."
        },
        {
          "category": "INDIAN POLITY",
          "question": "Which Article of the Indian Constitution directs the state to secure a Uniform Civil Code (UCC) for all citizens?",
          "options": [
            {"label": "A) Article 40", "is_correct": false},
            {"label": "B) Article 44", "is_correct": true},
            {"label": "C) Article 48", "is_correct": false},
            {"label": "D) Article 50", "is_correct": false},
          ],
          "explanation": "Article 44 in Part IV (Directive Principles of State Policy) directs the state to endeavor to secure a Uniform Civil Code."
        },
        {
          "category": "ECONOMICS & FINANCE",
          "question": "What is the benchmark interest rate at which the Reserve Bank of India (RBI) lends short-term funds to commercial banks?",
          "options": [
            {"label": "A) Reverse Repo Rate", "is_correct": false},
            {"label": "B) Repo Rate", "is_correct": true},
            {"label": "C) Cash Reserve Ratio (CRR)", "is_correct": false},
            {"label": "D) Statutory Liquidity Ratio (SLR)", "is_correct": false},
          ],
          "explanation": "The Repo Rate (Repurchasing Option) is the benchmark policy interest rate set by the RBI Monetary Policy Committee."
        },
        {
          "category": "ENVIRONMENT & GEOGRAPHY",
          "question": "Under which international convention are globally important wetlands designated to protect waterbird habitats and biodiversity?",
          "options": [
            {"label": "A) Ramsar Convention", "is_correct": true},
            {"label": "B) Kyoto Protocol", "is_correct": false},
            {"label": "C) Paris Agreement", "is_correct": false},
            {"label": "D) Basel Convention", "is_correct": false},
          ],
          "explanation": "The Ramsar Convention on Wetlands was signed in Ramsar, Iran in 1971 to promote conservation and sustainable wetland usage."
        }
      ]
    },
    "quote": {
      "quote": "The secret of getting ahead is getting started.",
      "author": "Mark Twain"
    },
    "sports": {
      "team1": "🇮🇳 INDIA",
      "score1": "186/3 (19.4 ov)",
      "team2": "🇦🇺 Australia",
      "score2": "175/8 (20 ov)",
      "status_text": "IND WON BY 7 WKS",
      "is_live": false,
    },
    "jobs": {
      "jobs": [
        {"role": "Senior Flutter Developer", "company": "Razorpay", "location": "Bengaluru", "salary": "₹24 - 36 LPA"},
        {"role": "Backend Engineer", "company": "Groww", "location": "Bengaluru", "salary": "₹22 - 32 LPA"},
      ]
    },
    "learn_today": {
      "title": "Did you know?",
      "fact": "Octopuses have three hearts, and two of them stop beating when they swim.",
      "source": "ScienceDaily"
    },
    "movies_ott": {
      "movies": [
        {
          "title": "Dune: Part Two", "platform": "JioCinema / Prime Video", "genre": "Sci-Fi / Adventure",
          "release_date": "Recently Released", "release_type": "New OTT Release", "language": "English / Hindi",
          "synopsis": "Paul Atreides unites with Chani and the Fremen to seek revenge against conspirators.",
          "imdb_rating": "8.5/10", "source": "JustWatch", "url": "https://www.justwatch.com/in/movie/dune-part-two"
        }
      ]
    },
    "movie_recs": {
      "recommendations": [
        {
          "title": "Dune: Part Two", "reason": "🔥 Trending #1 Sci-Fi Epic", "platform": "JioCinema / Prime",
          "genre": "Sci-Fi / Adventure", "rating": "8.5", "poster_url": "https://image.tmdb.org/t/p/w500/1pdfLPoWu8ZFiBChwvftL7wxIOX.jpg",
          "source": "JustWatch", "url": "https://www.justwatch.com/in/movie/dune-part-two"
        },
        {
          "title": "Panchayat Season 3", "reason": "✨ Top Rated Indian Comedy Drama", "platform": "Amazon Prime Video",
          "genre": "Comedy / Drama", "rating": "8.9", "poster_url": "https://image.tmdb.org/t/p/w500/q3U4nS63K4bH3v1hV4k5X.jpg",
          "source": "JustWatch", "url": "https://www.justwatch.com/in/tv-show/panchayat"
        }
      ]
    },
    "current_affairs": {
      "articles": [
        {"headline": "India advances renewable green energy corridor infrastructure phase II", "source": "The Hindu"},
        {"headline": "RBI holds repo rate steady; projects GDP growth at 7.2%", "source": "Economic Times"},
      ]
    },
    "founder_stories": {
      "founder": "Bhavish Aggarwal",
      "company": "Ola / Krutrim AI",
      "story": "Building India's first AI unicorn from the ground up, scaling indigenous computing and EV infrastructure.",
      "source": "YourStory"
    },
    "daily_motivation": {
      "quote": "Your only limitation is the one you set up in your own mind.",
      "author": "Daily Motivation"
    },
    "govt_exams": {
      "exams": [
        {"title": "UPSC CSE Prelims 2026", "status": "Notification Active", "date": "24 May 2026"},
        {"title": "SSC CGL Tier-1", "status": "Admit Card Available", "date": "18 Sep 2026"},
      ]
    },
    "crypto": {
      "cryptos": [
        {"name": "Bitcoin", "symbol": "BTC", "price": "\$64,250", "change": "+2.4%", "is_positive": true},
        {"name": "Ethereum", "symbol": "ETH", "price": "\$2,780", "change": "+1.8%", "is_positive": true},
      ]
    },
    "bullion": {
      "rates": [
        {"city": "New Delhi", "gold_24k": "₹1,50,370/10g", "silver": "₹2,35,000/kg"},
        {"city": "Mumbai", "gold_24k": "₹1,50,220/10g", "silver": "₹2,35,000/kg"},
        {"city": "Chennai", "gold_24k": "₹1,49,020/10g", "silver": "₹2,35,000/kg"},
      ]
    },
    "watchlist": {
      "stocks": [
        {"symbol": "RELIANCE", "price": "₹2,980.50", "change": "+1.2%", "is_positive": true},
        {"symbol": "TCS", "price": "₹4,210.00", "change": "+0.8%", "is_positive": true},
      ]
    },
    "space_tech": {
      "agency": "ISRO / NASA",
      "mission": "NISAR Satellite",
      "date": "2025-2026",
      "description": "Joint Earth observation satellite providing advanced radar imaging for global environmental monitoring.",
      "source": "ISRO"
    },
    "science_facts": {
      "field": "Astrophysics",
      "fact": "The James Webb Telescope detected complex carbon-bearing molecules in an infant star system 1,000 light-years away.",
      "source": "ScienceDaily"
    },
    "did_you_know": {
      "trivia": "Honey never spoils. Archaeologists have discovered 3,000-year-old honey in ancient Egyptian tombs that is still completely edible!",
      "source": "Wikipedia"
    },
    "internships": {
      "internships": [
        {"role": "Frontend Dev Intern", "company": "Swiggy", "stipend": "₹35,000/mo", "duration": "6 Months"},
        {"role": "Product Design Intern", "company": "Cred", "stipend": "₹30,000/mo", "duration": "3 Months"},
      ]
    },
    "wishes": {
      "greeting": "Good Morning!",
      "message": "Let's crush today's goals and make it count. You've got this!"
    },
    "vc_deals": {
      "deals": [
        {"company": "Zepto", "round": "Series F", "amount": "\$340M", "investor": "StepStone", "valuation": "\$5B"}
      ]
    },
    "upsc_daily": {
      "title": "Electoral Reforms & Transparency in Campaign Financing",
      "paper": "GS Paper II: Polity & Governance",
      "key_points": [
        "Supreme Court struck down Electoral Bonds Scheme as unconstitutional, violating Article 19(1)(a) (Right to Information).",
        "Section 29C of RPA 1951 and Companies Act Section 182 amendments were nullified.",
        "Applied Proportionality Test: voter's fundamental right to know outweighs donor privacy in democracy."
      ],
      "prelims_pointer": "Articles 19(1)(a), 324 (ECI plenary powers); Section 29C of Representation of the People Act 1951.",
      "mains_angle": "Examine the balance between curbing unaccounted cash in politics and ensuring donor transparency.",
      "source": "PIB & Supreme Court of India",
      "url": "https://pib.gov.in"
    }
  };
}
