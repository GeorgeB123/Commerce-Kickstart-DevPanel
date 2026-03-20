#!/bin/bash
set -eu

echo "Running Commerce Kickstart re-configuration..."

# Set environment variables
export WEB_ROOT=${WEB_ROOT:-$APP_ROOT}
export STATIC_DIR="$WEB_ROOT/sites/default/files"
export SETTINGS_DIR="$WEB_ROOT/sites/default"

# Create static files directory if needed
if [ ! -d "$STATIC_DIR" ]; then
    echo "Creating files directory..."
    mkdir -p "$STATIC_DIR"
fi

# Run composer install if composer.json exists
if [ -f "composer.json" ]; then
    echo "Installing Composer dependencies..."
    composer install
fi

# Generate hash salt
echo "Generating security hash salt..."
SALT=$(openssl rand -hex 32)
echo "$SALT" > .devpanel/salt.txt

# Set proper permissions
echo "Setting file permissions..."
chmod -R 775 "$STATIC_DIR" || true

# Check if database is empty (first run)
if ! drush status --fields=bootstrap 2>/dev/null | grep -q "Successful"; then
    echo "Database appears to be empty - first run detected"

    # Extract static files if available
    if [ -f ".devpanel/files.tgz" ]; then
        echo "Extracting static files..."
        tar -xzf .devpanel/files.tgz -C "$WEB_ROOT/sites/default/"
    fi

    # Import database dump if available
    if [ -f ".devpanel/db.sql.gz" ]; then
        echo "Importing database dump..."
        gunzip -c .devpanel/db.sql.gz > /tmp/db.sql
        drush sql-cli < /tmp/db.sql
        rm /tmp/db.sql
        echo "Database imported successfully"
    fi
fi

echo "Re-configuration complete"
