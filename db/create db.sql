-- Romance Novel Finder — Postgres Schema (with PK/FK relationships)
-- Includes optional fields noted in the design.
-- Safe to run multiple times (guards around extensions/types where relevant).

-- =========
-- Extensions
-- =========
CREATE EXTENSION IF NOT EXISTS unaccent;
CREATE EXTENSION IF NOT EXISTS pg_trgm;
CREATE EXTENSION IF NOT EXISTS btree_gin;
-- OPTIONAL (uncomment if you plan to store embeddings):
-- CREATE EXTENSION IF NOT EXISTS vector;  -- for pgvector

-- =====================
-- Helper: update stamps
-- =====================
CREATE OR REPLACE FUNCTION set_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at := NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- =================
-- Core Lookup/Meta
-- =================

-- Series
CREATE TABLE IF NOT EXISTS series (
  id          BIGSERIAL PRIMARY KEY,
  name        TEXT NOT NULL UNIQUE,
  created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at  TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
DO $$ BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_trigger WHERE tgname = 'series_set_updated_at'
  ) THEN
    CREATE TRIGGER series_set_updated_at
    BEFORE UPDATE ON series
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();
  END IF;
END $$;

-- Authors
CREATE TABLE IF NOT EXISTS authors (
  id         BIGSERIAL PRIMARY KEY,
  name       TEXT NOT NULL,
  alt_names  JSONB NOT NULL DEFAULT '[]'::jsonb,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT authors_name_uniq UNIQUE (name)
);
DO $$ BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_trigger WHERE tgname = 'authors_set_updated_at'
  ) THEN
    CREATE TRIGGER authors_set_updated_at
    BEFORE UPDATE ON authors
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();
  END IF;
END $$;

-- =========
-- Books
-- =========
CREATE TABLE IF NOT EXISTS books (
  isbn13         TEXT PRIMARY KEY CHECK (isbn13 ~ '^\d{13}$'),
  title          TEXT NOT NULL,
  subtitle       TEXT,                            -- optional
  series_id      BIGINT REFERENCES series(id) ON DELETE SET NULL,
  series_order   NUMERIC(6,2),                    -- optional
  pub_date       DATE,                            -- optional
  publisher      TEXT,                            -- optional
  page_count     INT CHECK (page_count IS NULL OR page_count >= 0),
  language_code  TEXT,                            -- optional (e.g., 'en')
  description    TEXT,                            -- optional (long text)
  rating_avg     NUMERIC(3,2) CHECK (rating_avg IS NULL OR (rating_avg >= 0 AND rating_avg <= 5)),
  rating_count   INT CHECK (rating_count IS NULL OR rating_count >= 0),

  extras         JSONB NOT NULL DEFAULT '{}'::jsonb,  -- optional, flexible bag

  -- Full-text search vector (stored, generated)
  fts            TSVECTOR GENERATED ALWAYS AS (
                    to_tsvector(
                      'english',
                      unaccent(coalesce(title,'')) || ' ' ||
                      unaccent(coalesce(subtitle,'')) || ' ' ||
                      unaccent(coalesce(description,''))
                    )
                  ) STORED,

  -- OPTIONAL: semantic embedding (requires pgvector extension)
  -- embedding      VECTOR(768),

  created_at     TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at     TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
DO $$ BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_trigger WHERE tgname = 'books_set_updated_at'
  ) THEN
    CREATE TRIGGER books_set_updated_at
    BEFORE UPDATE ON books
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();
  END IF;
END $$;

-- Many-to-many: Books ↔ Authors
CREATE TABLE IF NOT EXISTS book_authors (
  isbn13     TEXT NOT NULL REFERENCES books(isbn13) ON DELETE CASCADE,
  author_id  BIGINT NOT NULL REFERENCES authors(id) ON DELETE CASCADE,
  role       TEXT NOT NULL DEFAULT 'author', -- optional free-text role
  PRIMARY KEY (isbn13, author_id)
);

-- ======================
-- Controlled Vocabularies
-- ======================

-- Professions (curated)
CREATE TABLE IF NOT EXISTS professions (
  id        BIGSERIAL PRIMARY KEY,
  name      TEXT NOT NULL UNIQUE,
  aliases   JSONB NOT NULL DEFAULT '[]'::jsonb,  -- optional synonyms
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
DO $$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_trigger WHERE tgname = 'professions_set_updated_at') THEN
    CREATE TRIGGER professions_set_updated_at
    BEFORE UPDATE ON professions
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();
  END IF;
END $$;

-- Personalities (curated)
CREATE TABLE IF NOT EXISTS personalities (
  id        BIGSERIAL PRIMARY KEY,
  name      TEXT NOT NULL UNIQUE,
  axis      TEXT,                                -- optional (e.g., 'grumpy/sunshine')
  aliases   JSONB NOT NULL DEFAULT '[]'::jsonb,  -- optional synonyms
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
DO $$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_trigger WHERE tgname = 'personalities_set_updated_at') THEN
    CREATE TRIGGER personalities_set_updated_at
    BEFORE UPDATE ON personalities
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();
  END IF;
END $$;

-- Settings (curated)
CREATE TABLE IF NOT EXISTS settings (
  id         BIGSERIAL PRIMARY KEY,
  name       TEXT NOT NULL,                      -- e.g., 'Alaska', 'Cambridge'
  place_type TEXT,                               -- optional (city, small_town, college, resort, etc.)
  region     TEXT,                               -- optional
  era        TEXT,                               -- optional (contemporary, regency, etc.)
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT settings_unique UNIQUE (name, coalesce(place_type,''), coalesce(region,''), coalesce(era,''))
);
DO $$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_trigger WHERE tgname = 'settings_set_updated_at') THEN
    CREATE TRIGGER settings_set_updated_at
    BEFORE UPDATE ON settings
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();
  END IF;
END $$;

-- Tropes (curated)
CREATE TABLE IF NOT EXISTS tropes (
  id        BIGSERIAL PRIMARY KEY,
  name      TEXT NOT NULL UNIQUE,
  aliases   JSONB NOT NULL DEFAULT '[]'::jsonb,  -- optional synonyms
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
DO $$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_trigger WHERE tgname = 'tropes_set_updated_at') THEN
    CREATE TRIGGER tropes_set_updated_at
    BEFORE UPDATE ON tropes
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();
  END IF;
END $$;

-- ============
-- Characters
-- ============
CREATE TABLE IF NOT EXISTS characters (
  id         BIGSERIAL PRIMARY KEY,
  isbn13     TEXT NOT NULL REFERENCES books(isbn13) ON DELETE CASCADE,
  name       TEXT,           -- optional (character name)
  role       TEXT,           -- optional (hero, heroine, side, antagonist, etc.)
  gender     TEXT,           -- optional
  age        INT,            -- optional
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
DO $$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_trigger WHERE tgname = 'characters_set_updated_at') THEN
    CREATE TRIGGER characters_set_updated_at
    BEFORE UPDATE ON characters
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();
  END IF;
END $$;

-- Character ↔ Profession (many-to-many)
CREATE TABLE IF NOT EXISTS character_professions (
  character_id  BIGINT NOT NULL REFERENCES characters(id) ON DELETE CASCADE,
  profession_id BIGINT NOT NULL REFERENCES professions(id) ON DELETE RESTRICT,
  PRIMARY KEY (character_id, profession_id)
);

-- Character ↔ Personality (many-to-many)
CREATE TABLE IF NOT EXISTS character_personalities (
  character_id   BIGINT NOT NULL REFERENCES characters(id) ON DELETE CASCADE,
  personality_id BIGINT NOT NULL REFERENCES personalities(id) ON DELETE RESTRICT,
  PRIMARY KEY (character_id, personality_id)
);

-- ============
-- Book Facets
-- ============
-- Book ↔ Settings (many-to-many)
CREATE TABLE IF NOT EXISTS book_settings (
  isbn13     TEXT NOT NULL REFERENCES books(isbn13) ON DELETE CASCADE,
  setting_id BIGINT NOT NULL REFERENCES settings(id) ON DELETE RESTRICT,
  PRIMARY KEY (isbn13, setting_id)
);

-- Book ↔ Tropes (many-to-many)
CREATE TABLE IF NOT EXISTS book_tropes (
  isbn13   TEXT NOT NULL REFERENCES books(isbn13) ON DELETE CASCADE,
  trope_id BIGINT NOT NULL REFERENCES tropes(id) ON DELETE RESTRICT,
  PRIMARY KEY (isbn13, trope_id)
);

-- =================
-- Tags / Keywords
-- =================
CREATE TABLE IF NOT EXISTS tags (
  id           BIGSERIAL PRIMARY KEY,
  name         TEXT NOT NULL,
  slug         TEXT NOT NULL UNIQUE,          -- url-safe key
  type         TEXT,                          -- optional (genre, subgenre, creature, vibe, era, etc.)
  description  TEXT,                          -- optional
  parent_id    BIGINT REFERENCES tags(id) ON DELETE SET NULL,  -- optional hierarchy
  aliases      JSONB NOT NULL DEFAULT '[]'::jsonb,             -- optional synonyms
  is_canonical BOOLEAN NOT NULL DEFAULT TRUE,
  created_at   TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at   TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT tags_name_type_unique UNIQUE (name, coalesce(type,''))
);
DO $$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_trigger WHERE tgname = 'tags_set_updated_at') THEN
    CREATE TRIGGER tags_set_updated_at
    BEFORE UPDATE ON tags
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();
  END IF;
END $$;

-- Book ↔ Tags (many-to-many)
CREATE TABLE IF NOT EXISTS book_tags (
  isbn13     TEXT NOT NULL REFERENCES books(isbn13) ON DELETE CASCADE,
  tag_id     BIGINT NOT NULL REFERENCES tags(id) ON DELETE CASCADE,
  confidence NUMERIC(3,2),    -- optional (0.00–1.00)
  source     TEXT,            -- optional (e.g., 'editor','import:goodreads','nlp')
  PRIMARY KEY (isbn13, tag_id)
);

-- Character ↔ Tags (optional; many-to-many)
CREATE TABLE IF NOT EXISTS character_tags (
  character_id BIGINT NOT NULL REFERENCES characters(id) ON DELETE CASCADE,
  tag_id       BIGINT NOT NULL REFERENCES tags(id) ON DELETE CASCADE,
  confidence   NUMERIC(3,2),  -- optional
  source       TEXT,          -- optional
  PRIMARY KEY (character_id, tag_id)
);

-- =========
-- Indexing
-- =========

-- Full-text search index on books
CREATE INDEX IF NOT EXISTS idx_books_fts ON books USING GIN (fts);

-- Common FK indexes for join performance
CREATE INDEX IF NOT EXISTS idx_book_authors_author ON book_authors(author_id);
CREATE INDEX IF NOT EXISTS idx_book_authors_book   ON book_authors(isbn13);

CREATE INDEX IF NOT EXISTS idx_characters_book     ON characters(isbn13);
CREATE INDEX IF NOT EXISTS idx_char_prof_prof      ON character_professions(profession_id);
CREATE INDEX IF NOT EXISTS idx_char_pers_pers      ON character_personalities(personality_id);

CREATE INDEX IF NOT EXISTS idx_book_settings_setting ON book_settings(setting_id);
CREATE INDEX IF NOT EXISTS idx_book_tropes_trope     ON book_tropes(trope_id);

CREATE INDEX IF NOT EXISTS idx_tags_parent         ON tags(parent_id);
CREATE INDEX IF NOT EXISTS idx_tags_type           ON tags(type);
CREATE INDEX IF NOT EXISTS idx_book_tags_tag       ON book_tags(tag_id);
CREATE INDEX IF NOT EXISTS idx_book_tags_book      ON book_tags(isbn13);
CREATE INDEX IF NOT EXISTS idx_character_tags_tag  ON character_tags(tag_id);

-- Optional: speed up alias lookups (synonyms)
CREATE INDEX IF NOT EXISTS idx_tags_aliases_gin ON tags USING GIN (aliases jsonb_path_ops);

-- OPTIONAL: pgvector indexing (uncomment if you added the embedding column)
-- CREATE INDEX IF NOT EXISTS idx_books_embedding_ivfflat ON books USING ivfflat (embedding vector_l2_ops) WITH (lists = 100);
-- or
-- CREATE INDEX IF NOT EXISTS idx_books_embedding_hnsw ON books USING hnsw (embedding vector_l2_ops);
