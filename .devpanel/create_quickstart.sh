#!/bin/bash
set -eu

# Archives database and files for Docker image creation
# Used by GitHub Actions to create quickstart images

echo "Creating quickstart archive..."

# Export database
if drush status --fields=bootstrap 2>/dev/null | grep -q "Successful"; then
    echo "Exporting database..."
    drush sql-dump --gzip --result-file=.devpanel/db.sql
    echo "Database exported to .devpanel/db.sql.gz"
else
    echo "Warning: Database not initialized - skipping database export"
fi

# Archive files directory
if [ -d "web/sites/default/files" ]; then
    echo "Archiving files directory..."
    tar -czf .devpanel/files.tgz -C web/sites/default files
    echo "Files archived to .devpanel/files.tgz"
else
    echo "Warning: Files directory not found - skipping files archive"
fi

echo "Quickstart archive creation complete"
