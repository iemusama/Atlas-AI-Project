#!/bin/bash

###############################################################################
# Script to update requirements.txt with database dependencies
###############################################################################

echo "Updating requirements.txt with database dependencies..."

# Add SQLAlchemy and PostgreSQL driver if not already present
if ! grep -q "sqlalchemy" requirements.txt; then
    echo "" >> requirements.txt
    echo "# Database (PostgreSQL)" >> requirements.txt
    echo "sqlalchemy>=2.0.0" >> requirements.txt
    echo "psycopg2-binary>=2.9.9" >> requirements.txt
    echo "alembic>=1.13.0" >> requirements.txt
    echo "✓ Database dependencies added"
else
    echo "Database dependencies already present"
fi

echo "Updated requirements.txt"
