#!/usr/bin/env bash
set -Eeuo pipefail

: "${FORGEJO_DB_PASSWORD:?FORGEJO_DB_PASSWORD is required}"
: "${SONAR_DB_PASSWORD:?SONAR_DB_PASSWORD is required}"
: "${APP_DB_PASSWORD:?APP_DB_PASSWORD is required}"

psql --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" \
  --set=ON_ERROR_STOP=1 \
  --set=forgejo_password="$FORGEJO_DB_PASSWORD" \
  --set=sonar_password="$SONAR_DB_PASSWORD" \
  --set=app_password="$APP_DB_PASSWORD" <<'SQL'

SELECT format('CREATE ROLE forgejo LOGIN PASSWORD %L', :'forgejo_password') \gexec
CREATE DATABASE forgejo OWNER forgejo;

SELECT format('CREATE ROLE sonar LOGIN PASSWORD %L', :'sonar_password') \gexec
CREATE DATABASE sonar OWNER sonar;

SELECT format('CREATE ROLE application LOGIN PASSWORD %L', :'app_password') \gexec
CREATE DATABASE application OWNER application;

SQL

echo "Created Forgejo, SonarQube and application databases/users."
