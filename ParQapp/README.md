# ParQapp

Smart parking ecosystem built with Flutter and Supabase.

## Repository Structure

- **`ParQ/`** — Customer / Parking User Flutter application
- **`ParQ_Driver/`** — Driver Flutter application with Supabase integration
- **`supabase/`** — Supabase local configuration and SQL database schema (`config.toml`, `schema_reset.sql`)

## Tech Stack

- **Frontend:** Flutter (Dart `^3.11.0`), Riverpod, GoRouter, Google Maps / Flutter Map
- **Backend (BaaS):** Supabase (Auth, Realtime, PostgREST Data API)
- **Database:** PostgreSQL 17 (via Supabase)
- **Native Build:** Android (Gradle Kotlin DSL, Kotlin, Java 17), iOS

## Getting Started

### 1. Supabase Setup

Apply the schema in [`supabase/schema_reset.sql`](supabase/schema_reset.sql) (or the migrations in [`ParQ_Driver/supabase/migrations`](ParQ_Driver/supabase/migrations)) to your Supabase project.

### 2. Configure Environment (`ParQ_Driver`)

Copy the example environment file and fill in your Supabase project credentials:

```bash
cd ParQ_Driver
cp .env.example.json .env.json
```

### 3. Install Dependencies & Run

```bash
# Run ParQ_Driver
cd ParQ_Driver
flutter pub get
flutter run --dart-define-from-file=.env.json
```

```bash
# Run ParQ
cd ParQ
flutter pub get
flutter run
```
