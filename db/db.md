# Romance Novel Finder — Database Structure (Postgres)

## Core Entities
- **books**
  - isbn13 (PK)
  - title, subtitle
  - series_id, series_order
  - pub_date, publisher, page_count, language_code
  - description
  - rating_avg, rating_count
  - extras (JSONB for flexible fields)
  - fts (generated tsvector for full-text search)
  - embedding (optional, pgvector)

- **series**
  - id (PK)
  - name

- **authors**
  - id (PK)
  - name
  - alt_names (JSONB)

- **book_authors**
  - isbn13 (FK → books)
  - author_id (FK → authors)
  - role (author, editor, etc.)

## Characters
- **characters**
  - id (PK)
  - isbn13 (FK → books)
  - name (optional)
  - role (hero, heroine, side, antagonist, etc.)
  - gender (optional)
  - age (optional)

- **character_professions**
  - character_id (FK → characters)
  - profession_id (FK → professions)

- **character_personalities**
  - character_id (FK → characters)
  - personality_id (FK → personalities)

- **character_tags** (optional)
  - character_id (FK → characters)
  - tag_id (FK → tags)
  - confidence (optional)
  - source (optional)

## Controlled Vocabulary Tables
- **professions**
  - id (PK)
  - name
  - aliases (JSONB)

- **personalities**
  - id (PK)
  - name
  - axis (e.g., grumpy/sunshine)
  - aliases (JSONB)

- **settings**
  - id (PK)
  - name
  - place_type (city, small_town, college, resort, etc.)
  - region, era

- **tropes**
  - id (PK)
  - name
  - aliases (JSONB)

## Join Tables (many-to-many)
- **book_settings**
  - isbn13 (FK → books)
  - setting_id (FK → settings)

- **book_tropes**
  - isbn13 (FK → books)
  - trope_id (FK → tropes)

## Tags / Keywords
- **tags**
  - id (PK)
  - name (e.g., Fantasy, Vampire, Fairy, Hockey Romance)
  - slug (url-safe unique key)
  - type (genre, subgenre, creature, vibe, era, etc.)
  - description (optional)
  - parent_id (FK → tags.id) — supports hierarchy
  - aliases (JSONB) — synonyms / alternate names
  - is_canonical (boolean)

- **book_tags**
  - isbn13 (FK → books)
  - tag_id (FK → tags)
  - confidence (optional)
  - source (optional)
