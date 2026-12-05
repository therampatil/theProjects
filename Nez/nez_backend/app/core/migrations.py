"""Run lightweight database column migrations at startup.

Since we use ``Base.metadata.create_all`` (not Alembic), new columns on
existing tables must be added manually via ALTER TABLE.  This module runs
idempotent ``ADD COLUMN IF NOT EXISTS`` statements so the app can safely
be redeployed without a separate migration step.

Called once at application startup from ``app/main.py``.
"""

import logging
from sqlalchemy import text
from app.core.database import engine

logger = logging.getLogger(__name__)


def run_migrations() -> None:
    """Apply any pending column additions to existing tables."""
    migrations = [
        # ── v2: Email verification ─────────────────────────────────────────
        (
            "users",
            "is_email_verified",
            "ALTER TABLE users ADD COLUMN IF NOT EXISTS is_email_verified BOOLEAN NOT NULL DEFAULT FALSE",
        ),
        (
            "users",
            "email_verification_token",
            "ALTER TABLE users ADD COLUMN IF NOT EXISTS email_verification_token VARCHAR UNIQUE",
        ),
        # ── v3: Denormalised article category on interactions ──────────────
        (
            "interactions",
            "article_category",
            "ALTER TABLE interactions ADD COLUMN IF NOT EXISTS article_category VARCHAR",
        ),
        # ── v4: Drop cross-DB FK constraints ──────────────────────────────
        # Articles now live in a separate news DB, so FKs to articles(id)
        # in the user DB are invalid and must be removed.
        (
            "interactions",
            "drop_fk_article_id",
            "ALTER TABLE interactions DROP CONSTRAINT IF EXISTS interactions_article_id_fkey",
        ),
        (
            "bookmarks",
            "drop_fk_article_id",
            "ALTER TABLE bookmarks DROP CONSTRAINT IF EXISTS bookmarks_article_id_fkey",
        ),
        # ── v5: Drop legacy articles/categories tables from user DB ───────
        # These tables are no longer used; articles live in the news DB.
        (
            "articles",
            "drop_table",
            "DROP TABLE IF EXISTS articles CASCADE",
        ),
        (
            "categories",
            "drop_table",
            "DROP TABLE IF EXISTS categories CASCADE",
        ),
        # ── v6: Additional user preferences (goal and field_of_interest) ───
        (
            "users",
            "goal",
            "ALTER TABLE users ADD COLUMN IF NOT EXISTS goal VARCHAR",
        ),
        (
            "users",
            "field_of_interest",
            "ALTER TABLE users ADD COLUMN IF NOT EXISTS field_of_interest VARCHAR",
        ),
        # ── v7: OAuth Identity Tracking ────────────────────────────────────
        (
            "users",
            "auth_provider",
            "ALTER TABLE users ADD COLUMN IF NOT EXISTS auth_provider VARCHAR NOT NULL DEFAULT 'local'",
        ),
        (
            "users",
            "push_throttle",
            "ALTER TABLE users ADD COLUMN IF NOT EXISTS last_push_sent_at TIMESTAMPTZ",
        ),
        # ── vX: Notification enhancements ──────────────────────────────────
        (
            "notifications",
            "image_url",
            "ALTER TABLE notifications ADD COLUMN IF NOT EXISTS image_url VARCHAR",
        ),
        (
            "notifications",
            "deep_link",
            "ALTER TABLE notifications ADD COLUMN IF NOT EXISTS deep_link VARCHAR",
        ),
        (
            "notifications",
            "priority",
            "ALTER TABLE notifications ADD COLUMN IF NOT EXISTS priority VARCHAR NOT NULL DEFAULT 'normal'",
        ),
        (
            "notifications",
            "metadata_payload",
            "ALTER TABLE notifications ADD COLUMN IF NOT EXISTS metadata_payload TEXT",
        ),
        (
            "notifications",
            "scheduled_at",
            "ALTER TABLE notifications ADD COLUMN IF NOT EXISTS scheduled_at TIMESTAMPTZ",
        ),
        (
            "users",
            "provider_id",
            "ALTER TABLE users ADD COLUMN IF NOT EXISTS provider_id VARCHAR",
        ),
        (
            "users",
            "hashed_password_nullable",
            "ALTER TABLE users ALTER COLUMN hashed_password DROP NOT NULL",
        ),
        # ── v8: Emoji reactions table ───────────────────────────────────────
        (
            "article_reactions",
            "create_table",
            """
            CREATE TABLE IF NOT EXISTS article_reactions (
                id          SERIAL PRIMARY KEY,
                user_id     INTEGER NOT NULL,
                article_id  INTEGER NOT NULL,
                emoji       VARCHAR(8) NOT NULL,
                created_at  TIMESTAMPTZ DEFAULT NOW(),
                updated_at  TIMESTAMPTZ,
                CONSTRAINT uq_reaction_user_article UNIQUE (user_id, article_id)
            )
            """,
        ),
        (
            "article_reactions",
            "idx_user_id",
            "CREATE INDEX IF NOT EXISTS ix_article_reactions_user_id ON article_reactions (user_id)",
        ),
        (
            "article_reactions",
            "idx_article_id",
            "CREATE INDEX IF NOT EXISTS ix_article_reactions_article_id ON article_reactions (article_id)",
        ),
        # ── v9: Notification preferences ──────────────────────────────────
        (
            "users",
            "notif_morning",
            "ALTER TABLE users ADD COLUMN IF NOT EXISTS notif_morning BOOLEAN NOT NULL DEFAULT TRUE",
        ),
        (
            "users",
            "notif_afternoon",
            "ALTER TABLE users ADD COLUMN IF NOT EXISTS notif_afternoon BOOLEAN NOT NULL DEFAULT TRUE",
        ),
        (
            "users",
            "notif_streak",
            "ALTER TABLE users ADD COLUMN IF NOT EXISTS notif_streak BOOLEAN NOT NULL DEFAULT TRUE",
        ),
        (
            "users",
            "notif_weekly",
            "ALTER TABLE users ADD COLUMN IF NOT EXISTS notif_weekly BOOLEAN NOT NULL DEFAULT TRUE",
        ),
        (
            "users",
            "notif_followed",
            "ALTER TABLE users ADD COLUMN IF NOT EXISTS notif_followed BOOLEAN NOT NULL DEFAULT TRUE",
        ),
        # ── v10: Expand FCMToken token column length ──────────────────────
        (
            "fcm_tokens",
            "token_expand",
            "ALTER TABLE fcm_tokens ALTER COLUMN token TYPE VARCHAR(1024)",
        ),
    ]

    with engine.connect() as conn:
        for table, column, ddl in migrations:
            try:
                conn.execute(text(ddl))
                conn.commit()
                logger.info("[migration] Applied: %s.%s", table, column)
            except Exception as exc:
                conn.rollback()
                logger.warning(
                    "[migration] Skipped %s.%s: %s", table, column, exc
                )
