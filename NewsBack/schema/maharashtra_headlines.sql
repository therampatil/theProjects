-- ============================================================================
-- schema/maharashtra_headlines.sql
-- Table schema for Maharashtra Marathi Curated Headlines
--
-- Run this SQL in your Supabase SQL Editor once to create the dedicated
-- table for Maharashtra curated headlines.
-- ============================================================================

CREATE TABLE IF NOT EXISTS maharashtra_headlines (
    id               BIGSERIAL PRIMARY KEY,
    title            TEXT          NOT NULL,
    url              TEXT          NOT NULL UNIQUE,       -- conflict target
    source           TEXT,                                -- news publication name
    category         TEXT          DEFAULT 'Maharashtra',-- section / category
    overview         TEXT,                                -- AI summary in Marathi
    topic_of_news    TEXT,                                -- 2-4 word topic in Marathi
    image_url        TEXT,                                -- featured image URL
    published_at     TIMESTAMPTZ,                         -- publication timestamp
    language         TEXT          NOT NULL DEFAULT 'mr', -- detected language ('mr')
    is_breaking      BOOLEAN       DEFAULT FALSE,
    created_at       TIMESTAMPTZ   NOT NULL DEFAULT NOW(),
    updated_at       TIMESTAMPTZ   NOT NULL DEFAULT NOW()
);

-- Index on created_at for fast recency sorting (headline queries)
CREATE INDEX IF NOT EXISTS idx_maharashtra_headlines_created_at
ON maharashtra_headlines (created_at DESC);

-- Index on category
CREATE INDEX IF NOT EXISTS idx_maharashtra_headlines_category
ON maharashtra_headlines (category);

-- Index on language
CREATE INDEX IF NOT EXISTS idx_maharashtra_headlines_language
ON maharashtra_headlines (language);

-- Auto-update updated_at on row modification
CREATE OR REPLACE FUNCTION update_maharashtra_headlines_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER set_maharashtra_headlines_updated_at
BEFORE UPDATE ON maharashtra_headlines
FOR EACH ROW EXECUTE FUNCTION update_maharashtra_headlines_updated_at_column();
