#!/bin/bash
set -euo pipefail

COUNT=${1:-100000}
DB_USER="${BUSINESS_POSTGRES_USER:-business}"
DB_PASSWORD="${BUSINESS_POSTGRES_PASSWORD:-business_password}"
DB_NAME="${BUSINESS_POSTGRES_DB:-business}"
CONTAINER_NAME="business-postgres"
SQL_FILE="scripts/seed-100k-customers.sql"

if ! docker ps --format '{{.Names}}' | grep -q "^${CONTAINER_NAME}$"; then
	echo "Error: Container ${CONTAINER_NAME} is not running." >&2
	echo "Start it with: docker compose up -d ${CONTAINER_NAME}" >&2
	exit 1
fi

if [ ! -f "$SQL_FILE" ]; then
	echo "Error: SQL file not found at $SQL_FILE" >&2
	exit 1
fi

echo "Seeding ${COUNT} customers into ${DB_NAME}..."
# Note: PGPASSWORD environment is used inside container; we pass via env to docker exec
export PGPASSWORD="$DB_PASSWORD"
cat "$SQL_FILE" | docker exec -i -e PGPASSWORD="$DB_PASSWORD" "$CONTAINER_NAME" \
	psql -v COUNT="$COUNT" -U "$DB_USER" -d "$DB_NAME" -1 -v ON_ERROR_STOP=1

echo "Done. Verify with:"
echo "  docker exec -it ${CONTAINER_NAME} psql -U ${DB_USER} -d ${DB_NAME} -c \"SELECT COUNT(*) FROM customers;\""
