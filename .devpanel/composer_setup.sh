#!/bin/bash
set -eu

echo "Checking for composer files..."

# Generate composer.json if missing
if [ ! -f "composer.json" ]; then
    echo "composer.json not found - this shouldn't happen for Commerce Kickstart"
    exit 1
fi

# Generate composer.lock if missing
if [ ! -f "composer.lock" ]; then
    echo "composer.lock not found - generating..."
    composer install
fi

echo "Composer files ready"
