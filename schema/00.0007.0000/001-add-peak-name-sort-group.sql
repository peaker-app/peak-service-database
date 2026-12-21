CREATE TABLE IF NOT EXISTS "__EFMigrationsHistory" (
    "MigrationId" character varying(150) NOT NULL,
    "ProductVersion" character varying(32) NOT NULL,
    CONSTRAINT "PK___EFMigrationsHistory" PRIMARY KEY ("MigrationId")
);

START TRANSACTION;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260724145514_InitialPeakSchema') THEN
    CREATE EXTENSION IF NOT EXISTS postgis;
    CREATE EXTENSION IF NOT EXISTS unaccent;
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260724145514_InitialPeakSchema') THEN
    CREATE OR REPLACE FUNCTION immutable_unaccent(text)
    RETURNS text
    LANGUAGE sql IMMUTABLE PARALLEL SAFE STRICT
    AS $$ SELECT unaccent('unaccent', $1) $$;
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260724145514_InitialPeakSchema') THEN
    CREATE TABLE mountain_ranges (
        id uuid NOT NULL,
        name character varying(200) NOT NULL,
        parent_range_id uuid,
        created_at_utc timestamp with time zone NOT NULL,
        updated_at_utc timestamp with time zone NOT NULL,
        CONSTRAINT "PK_mountain_ranges" PRIMARY KEY (id),
        CONSTRAINT "FK_mountain_ranges_mountain_ranges_parent_range_id" FOREIGN KEY (parent_range_id) REFERENCES mountain_ranges (id) ON DELETE RESTRICT
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260724145514_InitialPeakSchema') THEN
    CREATE TABLE peaks (
        id uuid NOT NULL,
        wikidata_id character varying(20) NOT NULL,
        name character varying(200) NOT NULL,
        altitude_m integer NOT NULL,
        prominence_m integer,
        location geography (Point,4326) NOT NULL,
        country_code character(2),
        region character varying(120),
        range_id uuid,
        search_vector tsvector GENERATED ALWAYS AS (to_tsvector('simple', immutable_unaccent(name))) STORED,
        created_at_utc timestamp with time zone NOT NULL,
        updated_at_utc timestamp with time zone NOT NULL,
        CONSTRAINT "PK_peaks" PRIMARY KEY (id),
        CONSTRAINT "FK_peaks_mountain_ranges_range_id" FOREIGN KEY (range_id) REFERENCES mountain_ranges (id) ON DELETE SET NULL
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260724145514_InitialPeakSchema') THEN
    CREATE TABLE peak_names (
        id uuid NOT NULL,
        language_code character varying(12) NOT NULL,
        name character varying(200) NOT NULL,
        is_official boolean NOT NULL,
        peak_id uuid NOT NULL,
        CONSTRAINT "PK_peak_names" PRIMARY KEY (id),
        CONSTRAINT "FK_peak_names_peaks_peak_id" FOREIGN KEY (peak_id) REFERENCES peaks (id) ON DELETE CASCADE
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260724145514_InitialPeakSchema') THEN
    CREATE INDEX "IX_mountain_ranges_parent_range_id" ON mountain_ranges (parent_range_id);
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260724145514_InitialPeakSchema') THEN
    CREATE INDEX ix_peak_names_peak ON peak_names (peak_id);
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260724145514_InitialPeakSchema') THEN
    CREATE UNIQUE INDEX ux_peak_names_unique ON peak_names (peak_id, language_code, name);
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260724145514_InitialPeakSchema') THEN
    CREATE INDEX ix_peaks_altitude ON peaks (altitude_m DESC);
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260724145514_InitialPeakSchema') THEN
    CREATE INDEX ix_peaks_country ON peaks (country_code);
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260724145514_InitialPeakSchema') THEN
    CREATE INDEX ix_peaks_location ON peaks USING gist (location);
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260724145514_InitialPeakSchema') THEN
    CREATE INDEX "IX_peaks_range_id" ON peaks (range_id);
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260724145514_InitialPeakSchema') THEN
    CREATE INDEX ix_peaks_search ON peaks USING gin (search_vector);
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260724145514_InitialPeakSchema') THEN
    CREATE UNIQUE INDEX ux_peaks_wikidata ON peaks (wikidata_id);
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260724145514_InitialPeakSchema') THEN
    INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion")
    VALUES ('20260724145514_InitialPeakSchema', '10.0.10');
    END IF;
END $EF$;
COMMIT;

START TRANSACTION;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260724204358_AddPeakIngestion') THEN
    CREATE EXTENSION IF NOT EXISTS pg_trgm;
    CREATE EXTENSION IF NOT EXISTS postgis;
    CREATE EXTENSION IF NOT EXISTS unaccent;
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260724204358_AddPeakIngestion') THEN
    ALTER TABLE peaks ADD source_revision character varying(50);
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260724204358_AddPeakIngestion') THEN
    CREATE TABLE outbox_messages (
        id uuid NOT NULL,
        type character varying(500) NOT NULL,
        content text NOT NULL,
        occurred_at_utc timestamp with time zone NOT NULL,
        processed_at_utc timestamp with time zone,
        error text,
        CONSTRAINT "PK_outbox_messages" PRIMARY KEY (id)
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260724204358_AddPeakIngestion') THEN
    CREATE TABLE peak_ingestion_runs (
        id uuid NOT NULL,
        started_at_utc timestamp with time zone NOT NULL,
        finished_at_utc timestamp with time zone,
        peaks_created integer NOT NULL,
        peaks_updated integer NOT NULL,
        peaks_failed integer NOT NULL,
        status character varying(20) NOT NULL,
        error text,
        created_at_utc timestamp with time zone NOT NULL,
        updated_at_utc timestamp with time zone NOT NULL,
        CONSTRAINT "PK_peak_ingestion_runs" PRIMARY KEY (id)
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260724204358_AddPeakIngestion') THEN
    CREATE INDEX ix_outbox_messages_processed_at_utc ON outbox_messages (processed_at_utc);
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260724204358_AddPeakIngestion') THEN
    CREATE INDEX ix_peak_ingestion_runs_status_started ON peak_ingestion_runs (status, started_at_utc);
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260724204358_AddPeakIngestion') THEN
    INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion")
    VALUES ('20260724204358_AddPeakIngestion', '10.0.10');
    END IF;
END $EF$;
COMMIT;

START TRANSACTION;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260802204510_AddPeakImage') THEN
    ALTER TABLE peaks ADD image_url character varying(500);
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260802204510_AddPeakImage') THEN
    INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion")
    VALUES ('20260802204510_AddPeakImage', '10.0.10');
    END IF;
END $EF$;
COMMIT;

START TRANSACTION;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260812110522_AddPeakImageAttributionAndRunDiff') THEN
    ALTER TABLE peaks ADD image_author character varying(200);
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260812110522_AddPeakImageAttributionAndRunDiff') THEN
    ALTER TABLE peaks ADD image_credit_url character varying(500);
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260812110522_AddPeakImageAttributionAndRunDiff') THEN
    ALTER TABLE peaks ADD image_license character varying(60);
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260812110522_AddPeakImageAttributionAndRunDiff') THEN
    ALTER TABLE peaks ADD image_license_url character varying(500);
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260812110522_AddPeakImageAttributionAndRunDiff') THEN
    ALTER TABLE peak_ingestion_runs ADD peaks_unchanged integer NOT NULL DEFAULT 0;
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260812110522_AddPeakImageAttributionAndRunDiff') THEN
    INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion")
    VALUES ('20260812110522_AddPeakImageAttributionAndRunDiff', '10.0.10');
    END IF;
END $EF$;
COMMIT;

START TRANSACTION;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260813112933_AddOutboxRetryColumns') THEN
    DROP INDEX ix_outbox_messages_processed_at_utc;
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260813112933_AddOutboxRetryColumns') THEN
    ALTER TABLE outbox_messages ADD attempt_count integer NOT NULL DEFAULT 0;
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260813112933_AddOutboxRetryColumns') THEN
    ALTER TABLE outbox_messages ADD next_attempt_at_utc timestamp with time zone;
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260813112933_AddOutboxRetryColumns') THEN
    CREATE INDEX ix_outbox_messages_processed_at_utc ON outbox_messages (processed_at_utc, next_attempt_at_utc);
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260813112933_AddOutboxRetryColumns') THEN
    INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion")
    VALUES ('20260813112933_AddOutboxRetryColumns', '10.0.10');
    END IF;
END $EF$;
COMMIT;

START TRANSACTION;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261215234659_AddPeakAltitudeSource') THEN
    ALTER TABLE peaks ADD altitude_source character varying(20) NOT NULL DEFAULT 'Wikidata';
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261215234659_AddPeakAltitudeSource') THEN
    INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion")
    VALUES ('20261215234659_AddPeakAltitudeSource', '10.0.10');
    END IF;
END $EF$;
COMMIT;

START TRANSACTION;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261221230951_AddPeakNameSortGroup') THEN
    ALTER TABLE peaks ADD name_sort_group smallint GENERATED ALWAYS AS (CASE WHEN name ~ '^Q[1-9][0-9]*$' THEN 2 WHEN immutable_unaccent(left(name, 1)) ~ '^[A-Za-z]' THEN 0 ELSE 1 END) STORED NOT NULL;
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261221230951_AddPeakNameSortGroup') THEN
    CREATE INDEX ix_peaks_name_order ON peaks (name_sort_group, name, id);
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261221230951_AddPeakNameSortGroup') THEN
    INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion")
    VALUES ('20261221230951_AddPeakNameSortGroup', '10.0.10');
    END IF;
END $EF$;
COMMIT;

