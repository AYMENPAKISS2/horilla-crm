#!/bin/bash
set -e

echo "Starting Horilla CRM on Railway..."

# Extract DB host and port from DATABASE_URL if available
if [ -n "$DATABASE_URL" ]; then
    # Parse host:port from DATABASE_URL (format: postgres://user:pass@host:port/dbname)
    DB_HOST=$(echo "$DATABASE_URL" | sed -n 's|.*@\([^:/]*\).*|\1|p')
    DB_PORT=$(echo "$DATABASE_URL" | sed -n 's|.*:\([0-9]*\)/.*|\1|p')

    if [ -n "$DB_HOST" ] && [ -n "$DB_PORT" ]; then
        echo "Waiting for PostgreSQL at ${DB_HOST}:${DB_PORT}..."
        for i in $(seq 1 30); do
            if nc -z "$DB_HOST" "$DB_PORT" 2>/dev/null; then
                echo "PostgreSQL is ready!"
                break
            fi
            if [ "$i" -eq 30 ]; then
                echo "Warning: Could not connect to PostgreSQL after 30 attempts, proceeding anyway..."
            fi
            sleep 1
        done
    fi
fi

# Run migrations
echo "Running migrations..."
python manage.py migrate --noinput

# Collect static files
echo "Collecting static files..."
python manage.py collectstatic --noinput

echo "Starting server..."
exec "$@"
