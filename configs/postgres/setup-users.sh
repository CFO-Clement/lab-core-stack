#!/bin/bash
# Script to set up database users with passwords from environment variables

set -e

# Wait for PostgreSQL to be ready
until pg_isready -h localhost -p 5432; do
  echo "Waiting for PostgreSQL to be ready..."
  sleep 2
done

# Set passwords for users
psql -v ON_ERROR_STOP=1 <<-EOSQL
    ALTER USER n8n WITH PASSWORD '${N8N_DB_PASSWORD}';
    GRANT ALL PRIVILEGES ON DATABASE n8n TO n8n;


    ALTER USER woodpecker WITH PASSWORD '${WOODPECKER_DB_PASSWORD}';
    GRANT ALL PRIVILEGES ON DATABASE woodpecker TO woodpecker;
EOSQL

echo "Database users configured successfully"
