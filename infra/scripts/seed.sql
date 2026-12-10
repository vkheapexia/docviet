-- ==============================================================================
-- DocViet Local Seed Skeleton (DV-004)
-- Idempotent verification script. Real domain seed records (Creator, Admin,
-- sample Stories/Chapters) will be added in DV-015 / DV-016 after migrations.
-- ==============================================================================

DO $$
DECLARE
    expected_schemas TEXT[] := ARRAY[
        'identity',
        'catalog',
        'reading',
        'engagement',
        'creators',
        'media',
        'moderation',
        'admin'
    ];
    missing_schemas TEXT[];
    missing_extensions TEXT[];
BEGIN
    SELECT array_agg(s)
    INTO missing_schemas
    FROM unnest(expected_schemas) AS s
    WHERE NOT EXISTS (
        SELECT 1 FROM information_schema.schemata WHERE schema_name = s
    );

    IF missing_schemas IS NOT NULL THEN
        RAISE EXCEPTION 'Missing DocViet module schemas: %', missing_schemas;
    END IF;

    SELECT array_agg(e)
    INTO missing_extensions
    FROM unnest(ARRAY['unaccent', 'pg_trgm']) AS e
    WHERE NOT EXISTS (
        SELECT 1 FROM pg_extension WHERE extname = e
    );

    IF missing_extensions IS NOT NULL THEN
        RAISE EXCEPTION 'Missing PostgreSQL extensions: %', missing_extensions;
    END IF;

    RAISE NOTICE 'DocViet seed skeleton verified: all 8 module schemas and FTS extensions (unaccent, pg_trgm) are ready.';
END $$;

