#!/usr/bin/env bash
#
# PostgreSQL connection and routing check
#
# Usage:
#   ./check_db.sh
#
# Optional environment variables:
#   POSTGRES_HOST=localhost
#   POSTGRES_PORT=5432
#   POSTGRES_USER=practice
#   POSTGRES_PASSWORD=practice123
#   POSTGRES_DB=practice_db
#   RETRIES=10
#   RETRY_DELAY=2
#
# Example:
#   POSTGRES_HOST=localhost POSTGRES_PORT=5432 ./check_db.sh
# this is comment for the merge conflict
# create merge conflict here
set -Eeuo pipefail

# Connection settings can be overridden with environment variables.
DB_HOST="${POSTGRES_HOST:-localhost}"
DB_PORT="${POSTGRES_PORT:-5432}"
DB_USER="${POSTGRES_USER:-practice}"
DB_PASSWORD="${POSTGRES_PASSWORD:-practice123}"
DB_NAME="${POSTGRES_DB:-practice_db}"

# Retry settings for when PostgreSQL is still starting.
RETRIES="${RETRIES:-10}"
RETRY_DELAY="${RETRY_DELAY:-2}"

# Keep the password out of the psql command line.
export PGPASSWORD="$DB_PASSWORD"

# Print a helpful message if a command fails.
on_error() {
    local exit_code=$?
    echo
    echo "ERROR: The check stopped on line ${BASH_LINENO[0]}." >&2
    echo "Exit code: ${exit_code}" >&2
    echo "Check the connection settings and confirm PostgreSQL is running." >&2
    exit "$exit_code"
}
trap on_error ERR

# Check that psql is installed.
if ! command -v psql >/dev/null 2>&1; then
    echo "ERROR: psql was not found." >&2
    echo "Install the PostgreSQL client, then run this script again." >&2
    exit 1
fi

# Validate numeric settings before using them.
if ! [[ "$DB_PORT" =~ ^[0-9]+$ ]] || (( DB_PORT < 1 || DB_PORT > 65535 )); then
    echo "ERROR: POSTGRES_PORT must be a number from 1 to 65535." >&2
    exit 1
fi

if ! [[ "$RETRIES" =~ ^[0-9]+$ ]] || (( RETRIES < 1 )); then
    echo "ERROR: RETRIES must be a positive number." >&2
    exit 1
fi

if ! [[ "$RETRY_DELAY" =~ ^[0-9]+$ ]]; then
    echo "ERROR: RETRY_DELAY must be zero or a positive number." >&2
    exit 1
fi

echo "========================================"
echo " PostgreSQL Connection and Routing Check"
echo "========================================"
echo "Host:      $DB_HOST"
echo "Port:      $DB_PORT"
echo "Database:  $DB_NAME"
echo "User:      $DB_USER"
echo

# Wait for the server to accept connections.
echo "Waiting for PostgreSQL to become ready..."

connected=false
for ((attempt = 1; attempt <= RETRIES; attempt++)); do
    if pg_isready \
        --host="$DB_HOST" \
        --port="$DB_PORT" \
        --username="$DB_USER" \
        --dbname="$DB_NAME" \
        --quiet; then
        connected=true
        echo "PostgreSQL is accepting connections."
        break
    fi

    echo "Attempt $attempt/$RETRIES failed; retrying in ${RETRY_DELAY}s..."
    sleep "$RETRY_DELAY"
done

if [[ "$connected" != true ]]; then
    echo "ERROR: PostgreSQL did not become ready after $RETRIES attempts." >&2
    exit 1
fi

echo
echo "Running database checks..."
echo

# Run read-only checks and display the result.
psql \
    --host="$DB_HOST" \
    --port="$DB_PORT" \
    --username="$DB_USER" \
    --dbname="$DB_NAME" \
    --no-psqlrc \
    --set=ON_ERROR_STOP=1 \
    --pset=border=2 \
    --command="
        SELECT
            current_database()                 AS database_name,
            current_user                       AS connected_user,
            inet_server_addr()                 AS server_address,
            inet_server_port()                 AS server_port,
            current_setting('server_version')  AS postgres_version,
            pg_is_in_recovery()                AS is_replica;
    "

echo
echo "Checking that a simple query succeeds..."
psql \
    --host="$DB_HOST" \
    --port="$DB_PORT" \
    --username="$DB_USER" \
    --dbname="$DB_NAME" \
    --no-psqlrc \
    --set=ON_ERROR_STOP=1 \
    --tuples-only \
    --command="SELECT 'Query check: successful';"

echo
echo "All checks completed successfully."
