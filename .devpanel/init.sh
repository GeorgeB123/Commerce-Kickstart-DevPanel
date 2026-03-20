#!/bin/bash
set -eu -o pipefail

# Record start time
START_TIME=$(date +%s)

echo "Starting Commerce Kickstart initialization..."

# Install VSCode extensions for Codespaces compatibility
if command -v code-server &> /dev/null; then
    echo "Installing VSCode extensions..."
    code-server --install-extension bmewburn.vscode-intelephense-client || true
    code-server --install-extension mblode.drupal-8-twig || true
    code-server --install-extension eamodio.gitlens || true
fi

# Clean up any root-owned files
if [ -d "/workspace/lost+found" ]; then
    echo "Cleaning up lost+found directory..."
    rm -rf /workspace/lost+found/* || true
fi

# Install Composer dependencies
echo "Installing Composer dependencies..."
if [ -f "composer.json" ]; then
    composer install

    # Register composer-patches as trusted plugin if it exists
    if composer show cweagans/composer-patches &> /dev/null; then
        composer config --no-plugins allow-plugins.cweagans/composer-patches true
        composer update cweagans/composer-patches --with-dependencies
    fi
fi

# Create required directories
echo "Creating required directories..."
mkdir -p web/sites/default/files/private
mkdir -p config/sync

# Set permissions
chmod -R 775 web/sites/default/files || true

# Generate hash salt
echo "Generating security hash salt..."
SALT=$(openssl rand -hex 32)
echo "$SALT" > .devpanel/salt.txt

echo ""
echo "========================================="
echo "Commerce Kickstart environment ready!"
echo "========================================="
echo ""
echo "Next steps:"
echo "1. Visit your site URL in a browser"
echo "2. Run through the Drupal installation wizard"
echo "3. Select 'Commerce Kickstart' as the installation profile"
echo "4. Complete the installation to get the full demo store"
echo ""

# Calculate elapsed time
END_TIME=$(date +%s)
ELAPSED=$((END_TIME - START_TIME))
HOURS=$((ELAPSED / 3600))
MINUTES=$(((ELAPSED % 3600) / 60))
SECONDS=$((ELAPSED % 60))

echo "Initialization completed in ${HOURS}h ${MINUTES}m ${SECONDS}s"
