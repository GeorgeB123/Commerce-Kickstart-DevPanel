#!/bin/bash
set -eu

echo "Checking for database dump to import..."

# Check if database dump exists and database is empty
if [ -f ".devpanel/db.sql.gz" ]; then
    if ! drush status --fields=bootstrap 2>/dev/null | grep -q "Successful"; then
        echo "Found database dump - importing..."
        gunzip -c .devpanel/db.sql.gz | drush sql-cli
        echo "Database imported successfully"
    else
        echo "Database already initialized - skipping import"
    fi
else
    echo "No database dump found - manual installation will be required"
fi
