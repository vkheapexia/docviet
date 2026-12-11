#!/bin/sh
set -eu

# ==============================================================================
# DocViet PostgreSQL 17 Initialization Script (Local Docker)
# - Enables Vietnamese FTS extensions: unaccent, pg_trgm
# - Creates separated roles: migrator (DDL owner) & app (DML least-privilege)
# - Creates isolated schemas per Bounded Context (AGENTS.md)
# ==============================================================================

APP_USER="${POSTGRES_APP_USER:-docviet_app}"
APP_PASS="${POSTGRES_APP_PASSWORD:-CHANGE_ME_LOCAL_PG_APPPASS}"
MIGRATOR_USER="${POSTGRES_MIGRATOR_USER:-docviet_migrator}"
MIGRATOR_PASS="${POSTGRES_MIGRATOR_PASSWORD:-CHANGE_ME_LOCAL_PG_MIGRATORPASS}"
DB_NAME="${POSTGRES_DB:-docviet}"

psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$DB_NAME" \
  -v app_user="$APP_USER" \
  -v app_pass="$APP_PASS" \
  -v migrator_user="$MIGRATOR_USER" \
  -v migrator_pass="$MIGRATOR_PASS" \
  -v db_name="$DB_NAME" <<'EOSQL'
-- 1. Extensions for Vietnamese accent-insensitive & trigram search
CREATE EXTENSION IF NOT EXISTS unaccent;
CREATE EXTENSION IF NOT EXISTS pg_trgm;

-- 2. Roles (idempotent)
SELECT format('CREATE ROLE %I WITH LOGIN PASSWORD %L', :'migrator_user', :'migrator_pass')
WHERE NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = :'migrator_user')
\gexec

SELECT format('CREATE ROLE %I WITH LOGIN PASSWORD %L', :'app_user', :'app_pass')
WHERE NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = :'app_user')
\gexec

-- Allow both roles to connect to database
SELECT format('GRANT CONNECT ON DATABASE %I TO %I, %I', :'db_name', :'migrator_user', :'app_user')
\gexec

-- Allow migrator to manage EF Core migrations history table in public if needed
SELECT format('GRANT USAGE, CREATE ON SCHEMA public TO %I', :'migrator_user')
\gexec
SELECT format('GRANT USAGE ON SCHEMA public TO %I', :'app_user')
\gexec
EOSQL

# Create each bounded-context schema owned by migrator with DML grants to app
for schema in identity catalog reading engagement creators media moderation admin; do
  psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$DB_NAME" \
    -v schema="$schema" \
    -v migrator_user="$MIGRATOR_USER" \
    -v app_user="$APP_USER" <<'EOSQL'
SELECT format('CREATE SCHEMA IF NOT EXISTS %I AUTHORIZATION %I', :'schema', :'migrator_user')
\gexec
SELECT format('GRANT USAGE ON SCHEMA %I TO %I', :'schema', :'app_user')
\gexec
SELECT format('ALTER DEFAULT PRIVILEGES FOR ROLE %I IN SCHEMA %I GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO %I', :'migrator_user', :'schema', :'app_user')
\gexec
SELECT format('ALTER DEFAULT PRIVILEGES FOR ROLE %I IN SCHEMA %I GRANT USAGE, SELECT ON SEQUENCES TO %I', :'migrator_user', :'schema', :'app_user')
\gexec
EOSQL
done

echo "DocViet PostgreSQL initialization completed: 8 module schemas, unaccent, pg_trgm, migrator & app roles ready."
