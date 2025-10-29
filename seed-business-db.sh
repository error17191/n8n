#!/bin/bash

# Script to seed the Business database with sample data
# This can be run if the database already exists and you want to refresh the data

echo "Seeding Business database with sample data..."

# Default values
DB_USER="${BUSINESS_POSTGRES_USER:-business}"
DB_PASSWORD="${BUSINESS_POSTGRES_PASSWORD:-business_password}"
DB_NAME="${BUSINESS_POSTGRES_DB:-business}"
CONTAINER_NAME="business-postgres"

# Check if container is running
if ! docker ps | grep -q "$CONTAINER_NAME"; then
    echo "Error: Container $CONTAINER_NAME is not running."
    echo "Please start it with: docker-compose up -d business-postgres"
    exit 1
fi

# Execute the SQL script
echo "Executing SQL script..."
docker exec -i "$CONTAINER_NAME" psql -U "$DB_USER" -d "$DB_NAME" < business-init.sql

if [ $? -eq 0 ]; then
    echo "✓ Business database seeded successfully!"
    echo ""
    echo "Database connection details for Metabase:"
    echo "  Host: business-postgres"
    echo "  Port: 5432"
    echo "  Database: $DB_NAME"
    echo "  User: $DB_USER"
    echo "  Password: $DB_PASSWORD"
    echo ""
    echo "To connect this database in Metabase:"
    echo "  1. Go to http://localhost:3000"
    echo "  2. Settings > Admin Settings > Databases"
    echo "  3. Add Database > PostgreSQL"
    echo "  4. Use the connection details above"
else
    echo "✗ Error seeding database"
    exit 1
fi

