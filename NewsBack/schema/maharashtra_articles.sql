-- ============================================================================
-- schema/maharashtra_articles.sql
-- Table schema for Maharashtra Marathi News
--
-- Run this SQL in your Supabase SQL Editor once to create the dedicated
-- table for Maharashtra news.
-- ============================================================================

CREATE TABLE IF NOT EXISTS maharashtra_articles (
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

-- Index on created_at for fast recency sorting (feed queries)
CREATE INDEX IF NOT EXISTS idx_maharashtra_articles_created_at
ON maharashtra_articles (created_at DESC);

-- Index on category
CREATE INDEX IF NOT EXISTS idx_maharashtra_articles_category
ON maharashtra_articles (category);

-- Index on language
CREATE INDEX IF NOT EXISTS idx_maharashtra_articles_language
ON maharashtra_articles (language);

-- Auto-update updated_at on row modification
CREATE OR REPLACE FUNCTION update_maharashtra_articles_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER set_maharashtra_articles_updated_at
BEFORE UPDATE ON maharashtra_articles
FOR EACH ROW EXECUTE FUNCTION update_maharashtra_articles_updated_at_column();
