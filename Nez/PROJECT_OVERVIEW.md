# Nez — Project Overview

> **Nez** is a personalised news intelligence app for mobile (Android/iOS) built with Flutter and powered by a FastAPI backend. It delivers AI-analysed, bite-sized news breakdowns ranked by the user's reading habits, interests, and engagement history.

---

## Table of Contents

1. [High-Level Architecture](#high-level-architecture)
2. [Repository Structure](#repository-structure)
3. [Backend — nez_backend](#backend--nez_backend)
4. [Frontend — nez_app](#frontend--nez_app)
5. [Authentication Flow](#authentication-flow)
6. [Feed & Personalisation Engine](#feed--personalisation-engine)
7. [Key Features](#key-features)
8. [Known Build Issues](#known-build-issues)
9. [Running Locally](#running-locally)

---

## High-Level Architecture

```
┌─────────────────────────────────────────────────────────┐
│                     Flutter App (nez_app)                │
│  Android / iOS / macOS / Web / Linux / Windows           │
│  Riverpod · go_router · Dio · Firebase Messaging         │
└──────────────────────┬──────────────────────────────────┘
                       │  JWT-authenticated REST API
                       ▼
┌─────────────────────────────────────────────────────────┐
│               FastAPI Backend (nez_backend)              │
│  Uvicorn/Gunicorn · SQLAlchemy · Pydantic v2 · Groq AI   │
│  Firebase Admin SDK · Resend (email)                     │
└────────────┬────────────────────────┬───────────────────┘
             │                        │
     ┌───────▼───────┐      ┌─────────▼────────┐
     │   User DB      │      │    News DB        │
     │  (PostgreSQL)  │      │  (PostgreSQL)     │
     │  auth, prefs,  │      │  pre-analysed     │
     │  interactions  │      │  articles (R/O)   │
     └───────────────┘      └──────────────────┘
                                      ▲
                          (Populated by a separate
                           news ingestion backend)
```

The system uses a **dual-database** architecture:
- **User DB**: stores accounts, JWT sessions, bookmarks, interactions, preferences, reactions, notifications, and voting data.
- **News DB**: read-only store of AI-processed articles (`normalized_articles` table). Populated by a separate news-ingestion pipeline (not in this repo).

---

## Repository Structure

```
Nez/
├── nez_app/           # Flutter mobile application
│   ├── lib/
│   │   ├── main.dart
│   │   ├── firebase_options.dart
│   │   ├── routes/
│   │   ├── core/
│   │   ├── features/
│   │   └── shared/
│   ├── android/
│   ├── ios/
│   ├── pubspec.yaml
│   └── firebase.json
│
├── nez_backend/       # Python FastAPI backend
│   ├── app/
│   │   ├── main.py
│   │   ├── api/routes/
│   │   ├── core/
│   │   ├── models/
│   │   ├── repositories/
│   │   ├── schemas/
│   │   ├── services/
│   │   └── utils/
│   ├── requirements.txt
│   ├── render.yaml
│   └── .env
│
├── resources/
├── supabase_*.sql     # DB migration scripts
└── test_*.sh          # API testing scripts
```

---

## Backend — `nez_backend`

### Tech Stack

| Layer | Technology |
|---|---|
| Web framework | FastAPI 0.115+ |
| ASGI server | Uvicorn (dev) / Gunicorn + UvicornWorker (prod) |
| ORM | SQLAlchemy 2.0 |
| Validation | Pydantic v2 / pydantic-settings |
| Database driver | psycopg2-binary (PostgreSQL) |
| Authentication | JWT via python-jose, bcrypt via passlib |
| Push notifications | Firebase Admin SDK (firebase-admin) |
| AI / LLM | Groq API (groq SDK) |
| Email | Resend API or SMTP fallback |
| HTTP client | httpx (Google token verification) |

### Database Design (Dual-DB)

```
USER DB (read/write)               NEWS DB (read-only)
──────────────────────────         ─────────────────────────
users                              normalized_articles
user_preferences                   the_divide
interactions                       the_big_picture
bookmarks
article_reactions
debate_votes
followed_stories
story_updates
notifications
```

### Data Models

#### User DB Models

| Model | Table | Description |
|---|---|---|
| `User` | `users` | Account, auth provider (local/google), email verification, goal, field of interest |
| `UserPreference` | `user_preferences` | Per-category preference weights built from interactions |
| `Interaction` | `interactions` | Views, reads, likes, shares, bookmarks with timestamps |
| `Bookmark` | `bookmarks` | Saved articles (article ID + user ID) |
| `ArticleReaction` | `article_reactions` | Emoji reactions on articles |
| `DebateVote` | `debate_votes` | User's for/against vote on "The Divide" topics |
| `FollowedStory` | `followed_stories` | Stories a user has chosen to follow |
| `StoryUpdate` | `story_updates` | Articles auto-matched to followed stories |
| `Notification` | `notifications` | In-app + push notification records |

#### News DB Models (read-only)

| Model | Table | Description |
|---|---|---|
| `NewsArticle` | `normalized_articles` | AI-processed news with overview, why_this_matters, impact, category |
| `TheDivide` | — | Daily debate topic with argument_for, argument_against, vote counts |
| `TheBigPicture` | — | Deep-dive topic with layered content |
| `Headline` | — | Top headline records |

### API Routes

| Prefix | Description |
|---|---|
| `/auth` | Signup, login, Google OAuth, email verify, change password/email |
| `/feed` | Personalised feed, The Divide, The Big Picture |
| `/articles` | Article search, trending topics |
| `/headlines` | Latest headline articles |
| `/users` | Profile, preferences, FCM token registration |
| `/interactions` | Record views, reads, likes, shares |
| `/reactions` | Emoji reactions per article |
| `/chat` | AI chat about an article (Groq-powered) |
| `/followed-stories` | Follow/unfollow story keys, list updates |
| `/notifications` | Fetch & mark notifications as read |
| `/admin` | Admin-only operations |

### Core Services

#### `ranking_service.py` — Feed Personalisation
Scores each article with a combined **recency + category preference** score:
- **Recency score**: TODAY (< 12h) → 1_DAY (< 24h) → 2_DAYS (< 48h) → OLD
- **Category score**: User's learned preference weight for the article's category
- Fetches a 3× pool from the news DB, scores, sorts, and returns top-N

#### `interaction_service.py` — Preference Learning
Every interaction (view, read, like, share, bookmark) feeds a weight update:
```
total_weight = base_weight + (read_time × multiplier) + deep_read_bonus
user_preference[category] = min(current + total_weight, MAX)
```
This drives the personalised feed without any explicit ML model.

#### `story_update_detection_service.py` — Story Tracking
Periodically scans recent articles, calculates keyword overlap against followed story keys. Articles above similarity threshold (0.4) are linked as StoryUpdate records, and FCM push notifications sent to followers.

#### `fcm_service.py` — Push Notifications
Wraps Firebase Admin SDK with three modes: single device, multicast, and topic-based. Supports service account via file, JSON string env var, or default credentials.

### Configuration & Environment

| Variable | Description |
|---|---|
| `DATABASE_URL` | PostgreSQL connection string — User DB |
| `NEWS_DATABASE_URL` | PostgreSQL connection string — News DB (read-only) |
| `SECRET_KEY` | JWT signing secret |
| `ALGORITHM` | JWT algorithm (default: HS256) |
| `ACCESS_TOKEN_EXPIRE_MINUTES` | Token lifetime (default: 43,200 min = 30 days) |
| `GOOGLE_CLIENT_IDS` | Comma-separated OAuth client IDs |
| `GROQ_API_KEY` | Groq LLM API key for AI chat |
| `RESEND_API_KEY` | Resend.com API key for transactional email |
| `RESEND_FROM` | Sender address |
| `APP_BASE_URL` | Public base URL (used in email verification links) |
| `FIREBASE_SERVICE_ACCOUNT_PATH` | Path to Firebase service account JSON |
| `FIREBASE_SERVICE_ACCOUNT_JSON` | Firebase service account as JSON string |

### Deployment

Deployed on **Render** (Singapore region):
- Runtime: Python 3.11
- Start command: `gunicorn app.main:app --workers 2 --worker-class uvicorn.workers.UvicornWorker`
- The Flutter app fires a warm-up ping on startup to reduce Render free-tier cold-start latency.

---

## Frontend — `nez_app`

### Tech Stack

| Concern | Package |
|---|---|
| UI framework | Flutter (Dart SDK ^3.11) |
| State management | flutter_riverpod ^2.5.1 |
| Navigation | go_router ^14.2.0 |
| HTTP client | dio ^5.5.0 |
| Auth token storage | flutter_secure_storage |
| Google Sign-In | google_sign_in |
| Push notifications | firebase_messaging |
| Fonts | google_fonts |
| Sharing | share_plus |
| URL launching | url_launcher |
| Video | youtube_player_flutter |
| Persistence | shared_preferences, path_provider |

### App Entry Point & Theme

`lib/main.dart`:
1. Initialises Firebase
2. Initialises FCMService (push token registration)
3. Fires a warm-up ping to the backend
4. Sets system UI overlay style
5. Wraps app in ProviderScope (Riverpod root)

Design system:
- **NezColors** — design tokens (canvas, card, ink, coral, lavender, etc.)
- **NezTextStyle** — typography helpers
- **AppTheme** — ThemeData applied to MaterialApp.router

### Navigation & Routing

`go_router` with **auth-aware redirect**:

| Path | Screen |
|---|---|
| `/login` | LoginScreen |
| `/signup` | SignupScreen |
| `/verify-email` | VerifyEmailScreen |
| `/preferences` | PreferencesScreen (onboarding step 1) |
| `/preferences2` | Preferences2Screen (onboarding step 2) |
| `/home` | MainShell (bottom nav shell) |
| `/article/:id` | ArticleDeepLinkPage (deep link handler) |
| `/privacy-policy` | PrivacyPolicyScreen |
| `/terms-of-service` | TermsOfServiceScreen |

### Feature Modules

#### 0 — Home / Feed (`features/feed`)
Main news feed with category tabs:
`Followed News · News Feed · The Daily 12 · Laws · Business · Technology · Money · Society · Global · Environment · Career · Social · Education`

Screens: `NewHomeScreen` (primary), `HomeScreen` (legacy), `BigPictureScreen`

Providers: `feedProvider`, `headlinesProvider`, `searchArticlesProvider`, `dailyDivideProvider`, `bigPictureProvider`, `trendingTopicsProvider`

#### 1 — Explore (`features/explore`)
TikTok-style vertical swipe feed of full-card articles with interaction tracking, bookmarking, sharing, and AI chat.

#### 2 — Perspect (`features/perspect`)
"The Divide" debate feature — users vote for/against a daily debate topic and see community percentages.

#### 3 — Followed News (`features/followed_news`)
Lists followed stories with update badges; unread count drives bottom nav badge.

#### 4 — Profile (`features/profile`)
User profile, settings, preferences editing, bookmarks list, account management.

#### Impact Screen (`features/impact`)
Article detail with AI breakdown: What Happened · Why This Matters · What You Should Know.

#### Search (`features/search`)
Full-text search with trending topic chip shortcuts.

#### Notifications (`features/notifications`)
In-app notification centre.

#### Onboarding (`features/onboarding`)
Two-step preference selection after signup.

#### Auth (`features/auth`)
Login, Signup, Email Verify, Welcome screens.

### State Management (Riverpod)

```
ProviderScope (root)
  ├── authProvider          → AuthState (authenticated/loading/unauthenticated)
  ├── feedProvider          → AsyncValue<List<ApiArticle>>
  ├── headlinesProvider     → AsyncValue<List<ApiArticle>>
  ├── searchArticlesProvider.family(query)
  ├── dailyDivideProvider   → AsyncValue<DailyDivideData?>
  ├── bigPictureProvider    → AsyncValue<BigPictureData?>
  ├── bookmarksProvider     → Set<int>
  ├── hiddenArticlesProvider → Set<int>
  ├── notificationsProvider
  ├── followedStoriesProvider
  └── appRouterProvider     → GoRouter
```

---

## Authentication Flow

```
User opens app
     │
authProvider checks SecureStorage for JWT
     │
     ├─ No token → /login
     │       ├─ Email/Password → POST /auth/login → JWT stored
     │       └─ Google Sign-In → POST /auth/google → JWT stored
     │
     ├─ Email unverified → /verify-email (polling loop)
     │       └─ On verify → /preferences or /home
     │
     └─ JWT valid → /preferences (new user) or /home (returning)
```

- Tokens expire after **30 days**
- Google accounts auto-verified (no email step)
- JWT stored in flutter_secure_storage (Keychain/Keystore)
- Dio interceptor attaches `Authorization: Bearer <token>` to all requests

---

## Feed & Personalisation Engine

```
User opens feed
     │
GET /feed (JWT)
     │
Backend:
  1. Load user preferences (category weights from UserPreference table)
  2. Fetch latest 3×N articles from News DB
  3. Score each: score = recency_score + category_score(user_prefs)
  4. Sort descending, return top N
     │
Flutter:
  feedProvider caches articles
  User swipes / reads / likes / shares
     │
POST /interactions (article_id, type, read_time)
     │
Backend:
  1. Look up article category from News DB
  2. weight = base + read_time×multiplier + deep_read_bonus
  3. Update UserPreference[category] (capped at MAX)
  4. Next feed reflects updated preferences
```

---

## Key Features

| Feature | Description |
|---|---|
| **Personalised Feed** | Articles ranked by recency + learned category preferences |
| **AI Article Breakdown** | overview, why-it-matters, impact generated per article |
| **The Divide** | Daily debate with community for/against voting |
| **The Big Picture** | Multi-layer deep-dive on complex topics |
| **Explore (Swipe Feed)** | TikTok-style vertical card feed |
| **Followed Stories** | Follow topics, get push notifications on updates |
| **AI Chat** | Ask Groq AI questions about any article |
| **Emoji Reactions** | React to articles; persisted per-user |
| **Bookmarks** | Save articles for later |
| **Search** | Full-text search with trending topic shortcuts |
| **Push Notifications** | Firebase Cloud Messaging for story updates |
| **Google Sign-In** | OAuth 2.0 alongside email/password |
| **Email Verification** | One-time token links via Resend or SMTP |
| **Deep Links** | `nez://article/<id>` opens directly in the app |

---

## Known Build Issues

> These are **active bugs** blocking the app from compiling:

### 1. Missing `url` getter on `ApiArticle`

**Files affected:**
- `lib/features/feed/presentation/widgets/headline_card.dart:274`
- `lib/features/feed/presentation/widgets/nez_home_headline_card.dart:304`
- `lib/features/explore/presentation/widgets/explore_article_page.dart:346`

**Cause:** Code references `widget.article.url` but `ApiArticle` exposes `articleUrl` (nullable `String?`).

**Fix:** Replace `widget.article.url` with `widget.article.articleUrl ?? ''`

### 2. Missing `interactionServiceProvider` in `ExploreArticlePage`

**File:** `lib/features/explore/presentation/widgets/explore_article_page.dart:55,66,85`

**Cause:** `interactionServiceProvider` is referenced but never imported/defined in this file.

**Fix:** Import and wire up the provider from the interactions feature/service layer.

---

## Running Locally

### Backend

```bash
cd nez_backend
python -m venv venv
source venv/bin/activate
pip install -r requirements.txt
cp .env.example .env      # fill in DATABASE_URL, NEWS_DATABASE_URL, etc.
uvicorn app.main:app --reload --port 8000
# API docs: http://localhost:8000/docs
```

### Flutter App

```bash
cd nez_app
flutter pub get
flutter run                              # auto-picks available device
flutter run -d android                   # Android emulator
flutter run -d web-server --web-port 8080  # Web
```

> **Note:** macOS desktop builds require Xcode CLI tools (`xcode-select --install`).
> If `xcodebuild` is not in PATH, use an Android emulator or web target instead.
