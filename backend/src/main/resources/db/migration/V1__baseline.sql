-- ===========================================================================
-- V1 — Catalog baseline
--
-- Establishes the catalog backbone: modules and the lessons inside them.
--
-- THE CONTENT BOUNDARY, MADE PHYSICAL
--   There is no `body`, `html` or `markdown` column anywhere in this schema,
--   and that is deliberate. Lesson prose and interactive visualizations live
--   in the frontend as Markdown and Vue components, under version control.
--   `lesson.content_key` is the pointer that joins the two halves.
--
--   The database therefore cannot quietly become a CMS: there is nowhere to
--   put prose even if someone were tempted.
--
-- MIGRATION RULES
--   Forward-only. Once this file has run anywhere it is immutable — Flyway
--   checksums it, and an edit fails the next startup. Corrections ship as V2.
-- ===========================================================================

-- ---------------------------------------------------------------------------
-- learning_module — a top-level area of study ("Java Atlas", "Spring Atlas").
-- ---------------------------------------------------------------------------
CREATE TABLE learning_module
(
    id            BIGSERIAL     PRIMARY KEY,

    -- URL-safe identifier: /learn/java-atlas. Stable and public, unlike `id`,
    -- which is an internal detail that should never appear in a URL.
    slug          VARCHAR(120)  NOT NULL,

    title         VARCHAR(200)  NOT NULL,
    summary       VARCHAR(500)  NOT NULL,

    -- Icon name resolved by the frontend icon set. A name, not an asset path,
    -- so the frontend stays free to change how icons are rendered.
    icon          VARCHAR(60),

    difficulty    VARCHAR(20)   NOT NULL,

    -- Curated ordering. Sparse values (10, 20, 30) leave room to insert a
    -- module later without rewriting every sibling row.
    display_order INTEGER       NOT NULL,

    -- Lets unfinished content exist in the database without being reachable.
    published     BOOLEAN       NOT NULL DEFAULT FALSE,

    created_at    TIMESTAMPTZ   NOT NULL DEFAULT now(),
    updated_at    TIMESTAMPTZ   NOT NULL DEFAULT now(),

    CONSTRAINT uq_learning_module_slug UNIQUE (slug),

    -- The enum lives in two places (here and in Java) on purpose. The database
    -- must reject bad data written by anything at all — a migration, a psql
    -- session, a future service — not only by this application.
    CONSTRAINT ck_learning_module_difficulty
        CHECK (difficulty IN ('BEGINNER', 'INTERMEDIATE', 'ADVANCED')),

    CONSTRAINT ck_learning_module_display_order CHECK (display_order >= 0)
);

COMMENT ON TABLE learning_module IS
    'A top-level area of study. Contains no lesson content — see lesson.content_key.';

-- Serves the primary catalog query: published modules in curated order.
CREATE INDEX idx_learning_module_published_order
    ON learning_module (published, display_order);


-- ---------------------------------------------------------------------------
-- lesson — a single unit of study within a module.
-- ---------------------------------------------------------------------------
CREATE TABLE lesson
(
    id                BIGSERIAL    PRIMARY KEY,
    module_id         BIGINT       NOT NULL,

    -- Unique within its module, not globally: /java-atlas/collections and
    -- /spring-atlas/collections may both legitimately exist.
    slug              VARCHAR(120) NOT NULL,

    title             VARCHAR(200) NOT NULL,
    summary           VARCHAR(500),

    -- THE CONTENT BOUNDARY. Resolves to a frontend asset — a Markdown file or
    -- a Vue visualization component — never to content stored here.
    content_key       VARCHAR(200) NOT NULL,

    estimated_minutes SMALLINT     NOT NULL,
    display_order     INTEGER      NOT NULL,
    published         BOOLEAN      NOT NULL DEFAULT FALSE,

    created_at        TIMESTAMPTZ  NOT NULL DEFAULT now(),
    updated_at        TIMESTAMPTZ  NOT NULL DEFAULT now(),

    -- Deleting a module removes its lessons. Lessons have no meaning without a
    -- parent, so cascading is correct here rather than merely convenient.
    CONSTRAINT fk_lesson_module
        FOREIGN KEY (module_id) REFERENCES learning_module (id) ON DELETE CASCADE,

    CONSTRAINT uq_lesson_slug_per_module UNIQUE (module_id, slug),
    CONSTRAINT ck_lesson_estimated_minutes CHECK (estimated_minutes > 0),
    CONSTRAINT ck_lesson_display_order CHECK (display_order >= 0)
);

COMMENT ON COLUMN lesson.content_key IS
    'Pointer to frontend content (Markdown or Vue component). Content is never stored in the database.';

-- Covers "lessons of module X in order", the dominant read on this table.
-- PostgreSQL creates no index for a foreign key automatically, so this also
-- keeps the cascading delete from degrading into a sequential scan.
CREATE INDEX idx_lesson_module_order
    ON lesson (module_id, display_order);
