# Commerce Kickstart - devPanel Configuration

This directory contains devPanel-specific configuration for the Commerce Kickstart template.

## Scripts

### Initialization Scripts

- **init.sh** - Main initialization script (runs on first container start)
  - Installs VSCode extensions
  - Runs composer install
  - Creates required directories
  - Generates security hash salt
  - Displays next steps for manual installation

- **re-config.sh** - Runs when container configuration changes
  - Sets up environment variables
  - Runs composer install
  - Generates hash salt
  - Imports database dump if available (first run only)
  - Sets file permissions

- **init-container.sh** - Database import handler
  - Checks for database dump file
  - Imports if database is empty

### Utility Scripts

- **composer_setup.sh** - Generates composer files if missing
- **custom_package_installer.sh** - Install system packages (use sudo)
- **install** - Installation instructions script
- **warm** - Cache warming utility
- **create_quickstart.sh** - Creates database/files archive for Docker images

### Configuration Files

- **config.yml** - Git hooks for automated deployment on push
- **settings.devpanel.php** - Drupal settings for devPanel environment
- **drupal-settings.patch** - Patch to include devPanel settings in settings.php

## Environment Variables

The following environment variables are used by devPanel:

- `DP_DATABASE_NAME` - Database name
- `DP_DATABASE_USER` - Database username
- `DP_DATABASE_PASS` - Database password
- `DP_DATABASE_HOST` - Database host
- `DP_DATABASE_PORT` - Database port
- `DP_HOSTNAME` - Site hostname for trusted host patterns

## Manual Installation Workflow

1. devPanel provisions the environment and runs initialization scripts
2. Visit your site URL in a browser
3. Run through the Drupal installation wizard
4. Select "Commerce Kickstart" as the installation profile
5. Complete installation to get the full demo store

## Optional Quickstart Mode

To enable pre-installed database:

1. Install and configure your site manually
2. Run `./devpanel/create_quickstart.sh` to create database/files archives
3. Commit `.devpanel/db.sql.gz` and `.devpanel/files.tgz`
4. New environments will automatically import this data on first run

## File Permissions

The scripts automatically set proper permissions:
- `web/sites/default/files` - 775
- `.devpanel/salt.txt` - Generated automatically
