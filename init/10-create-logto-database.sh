#!/bin/sh
set -eu

psql --set=ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" \
  --set=logto_db="$LOGTO_DB_NAME" \
  --set=logto_user="$LOGTO_DB_USER" \
  --set=logto_password="$LOGTO_DB_PASSWORD" <<'SQL'
SELECT format('CREATE ROLE %I LOGIN PASSWORD %L CREATEROLE', :'logto_user', :'logto_password')
WHERE NOT EXISTS (SELECT FROM pg_roles WHERE rolname = :'logto_user')
\gexec
SELECT format('CREATE DATABASE %I OWNER %I', :'logto_db', :'logto_user')
WHERE NOT EXISTS (SELECT FROM pg_database WHERE datname = :'logto_db')
\gexec
ALTER ROLE :"logto_user" CREATEROLE;
SQL