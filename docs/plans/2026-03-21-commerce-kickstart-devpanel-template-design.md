# Commerce Kickstart devPanel Template - Design Document

**Date:** 2026-03-21
**Status:** Approved
**Author:** Design collaboration with user

## Overview

Convert the [centarro/commerce-kickstart-project](https://github.com/centarro/commerce-kickstart-project) repository into a multi-environment devPanel template following the patterns established by [drupalforge/umami](https://github.com/drupalforge/umami) and [drupalforge/drupal_cms](https://github.com/drupalforge/drupal_cms).

## Objectives

- Create a reusable devPanel template for Commerce Kickstart 5.x
- Support three development environments: devPanel (cloud), DDEV (local), and GitHub Codespaces
- Include full demo store content via Commerce Kickstart's standard installation
- Enable manual installation workflow where users run the Drupal installer themselves
- Follow professional devPanel template patterns

## Requirements

### Functional Requirements
1. Users can deploy via devPanel, DDEV, or Codespaces with one command
2. Manual Drupal installation via UI (not automated)
3. Commerce Kickstart installation profile available during install
4. Full demo store content installed when Commerce Kickstart profile is selected
5. All three environments use consistent PHP/database versions

### Non-Functional Requirements
1. Fast provisioning (2-3 minutes for cloud environments)
2. Clear, concise documentation
3. Minimal configuration - leverage defaults where possible
4. Follow established drupalforge template patterns

## Architecture

### Repository Structure

```
commerce-kickstart-template/
├── .devpanel/           # devPanel configuration
│   ├── drush/Commands/  # Custom Drush commands
│   ├── config.yml       # Git hooks for auto-deployment
│   ├── composer_setup.sh
│   ├── custom_package_installer.sh
│   ├── init-container.sh
│   ├── init.sh
│   ├── re-config.sh
│   ├── settings.devpanel.php
│   ├── drupal-settings.patch
│   ├── install
│   ├── warm
│   ├── create_quickstart.sh
│   └── readme.md
├── .ddev/               # DDEV local development config
│   ├── config.yaml
│   └── commands/web/    # Optional helper commands
├── .devcontainer/       # GitHub Codespaces config
│   ├── devcontainer.json
│   └── docker-compose.yml
├── .github/             # GitHub workflows
│   └── workflows/
│       └── test.yml
├── web/                 # Drupal root (from commerce-kickstart)
├── config/              # Configuration management
├── drush/               # Drush commands
├── recipes/             # Drupal recipes (if used)
├── scripts/             # Utility scripts
├── patches/             # Patches directory
├── composer.json        # Dependencies
├── composer.lock
├── .env.example
├── .gitignore
└── README.md
```

### Base Layer

The foundation is the **commerce-kickstart-project** Composer template:
- Maintains all existing Drupal Commerce structure
- Keeps composer.json dependencies intact
- Preserves any existing configuration
- Uses Commerce Kickstart's built-in installation profile

### Environment Layers

Three environment configurations wrap the base:

1. **devPanel** - Cloud development environments
2. **DDEV** - Local Docker-based development
3. **Codespaces** - Browser-based VS Code development

All three environments:
- Use the same PHP version
- Use the same database version (MariaDB)
- Run `composer install` during setup
- Point to `web/` as the document root
- Allow manual Drupal installation via browser

## Component Details

### 1. devPanel Configuration (`.devpanel/`)

Based on drupalforge/drupal_cms patterns.

#### Key Files

**`init.sh`** - Main initialization script (runs once on first container start):
- Install VSCode extensions for Codespaces compatibility
- Run `composer install`
- Create required directories (private files, config sync)
- Generate hash salt for Drupal security
- **Skip** auto-installation (user will install manually)
- Clear cache and warm

**`re-config.sh`** - Container reconfiguration (runs on every start):
- Set up environment variables
- Create directories if needed
- Run `composer install`
- Generate hash salt
- Import database dump if exists (optional quickstart mode)
- Set proper file permissions (775 for files directory)

**`settings.devpanel.php`** - Drupal environment configuration:
- Database connection from environment variables
- Hash salt from `.devpanel/salt.txt`
- Config sync directory path
- Private files path
- Trusted host patterns

**`config.yml`** - Git hooks for automated deployment:
```yaml
hooks:
  git_hooks:
    push:
      main:
        - "composer -n install --no-dev >> /tmp/composer_main.txt"
      develop:
        - "composer -n install >> /tmp/composer_develop.txt"
```

**`init-container.sh`** - Database import logic:
- Check for database dump (`db.sql.gz`)
- Import if database is empty
- Extract files from `files.tgz` if present

**`composer_setup.sh`** - Generate composer files if missing

**`custom_package_installer.sh`** - Install system packages with sudo

**`drupal-settings.patch`** - Patch to include devPanel settings

**`install`**, **`warm`** - Utilities for installation and cache warming

**`create_quickstart.sh`** - Archive database and files for Docker images

### 2. DDEV Configuration (`.ddev/`)

**`config.yaml`** - Main DDEV configuration:
```yaml
name: commerce-kickstart
type: drupal10  # or drupal11
php_version: "8.2"  # Match Commerce Kickstart requirements
database:
  type: mariadb
  version: "10.6"
webserver_type: nginx-fpm
docroot: web
```

**`.ddev/commands/web/install-site`** (optional helper):
- Custom command to run Drush site-install
- Helps users who prefer command-line installation
- Applies Commerce Kickstart profile

**Workflow:**
```bash
ddev start
ddev composer install
# Visit site URL, run Drupal installer
# OR: ddev install-site
```

### 3. Codespaces Configuration (`.devcontainer/`)

**`devcontainer.json`** - VS Code configuration:
```json
{
  "name": "Commerce Kickstart",
  "dockerComposeFile": "docker-compose.yml",
  "service": "web",
  "workspaceFolder": "/workspace",
  "features": {
    "ghcr.io/devcontainers/features/php:1": {
      "version": "8.2"
    }
  },
  "extensions": [
    "xdebug.php-debug",
    "bmewburn.vscode-intelephense-client",
    "mblode.drupal-8-twig"
  ],
  "forwardPorts": [8080, 3306],
  "postCreateCommand": "composer install"
}
```

**`docker-compose.yml`** - Service definitions:
- Web container (PHP + Nginx)
- Database container (MariaDB)
- Volume mounts for persistent data

### 4. Demo Content Strategy

**Approach:** Use Commerce Kickstart's standard installation profile

- No custom demo content configuration needed
- When users select "Commerce Kickstart" during Drupal installation, the profile handles demo content
- Full demo store with products, categories, customers, orders included out-of-box
- Keep it simple - rely on what Commerce Kickstart provides

### 5. Git Workflow & Automation

**`.gitignore`** - Combined patterns:
```
# Composer dependencies
/vendor/
/web/core/
/web/modules/contrib/
/web/themes/contrib/

# User uploads
/web/sites/default/files/

# Environment-specific
.env
/web/sites/*/settings.local.php

# DDEV/devPanel artifacts
/.ddev/.gitignore
/.ddev/db_snapshots/
/.devpanel/salt.txt
```

**`.github/workflows/test.yml`** - Automated testing:
```yaml
name: Test
on: [pull_request]
jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: shivammathur/setup-php@v2
        with:
          php-version: '8.2'
      - run: composer install
      - run: composer validate
```

**Template Usage Model:**
- Users click "Use this template" on GitHub
- Creates a clean copy (not a fork)
- Users can customize for their own commerce site

### 6. Documentation

**Main `README.md`** structure:
```markdown
# Commerce Kickstart - devPanel Template

One-click Drupal Commerce development environment.

## Quick Start

### Option 1: devPanel (Cloud)
1. Click "Deploy to devPanel" button
2. Wait for provisioning (2-3 minutes)
3. Visit your site URL
4. Run through Drupal installer, select "Commerce Kickstart"

### Option 2: DDEV (Local)
1. Clone this repository
2. Run `ddev start`
3. Run `ddev composer install`
4. Visit site, run Drupal installer

### Option 3: GitHub Codespaces
1. Click "Code → Codespaces → Create codespace"
2. Wait for container build
3. Open forwarded port
4. Run Drupal installer

## What's Included
- Drupal 10/11 with Commerce Kickstart 5.x
- Full demo store content
- Pre-configured development environments
- Drush integration

## Requirements
- (devPanel) devPanel account
- (DDEV) Docker Desktop
- (Codespaces) GitHub account
```

**`.devpanel/readme.md`** - devPanel-specific notes

## Implementation Plan

### Phase 1: Repository Setup
1. Clone centarro/commerce-kickstart-project
2. Keep all existing Commerce files
3. Initialize as new git repository

### Phase 2: Add devPanel Configuration
1. Copy `.devpanel/` structure from drupalforge/drupal_cms
2. Modify `init.sh` to skip auto-install
3. Keep database import logic in `init-container.sh`
4. Update `settings.devpanel.php` with Commerce-specific settings
5. Configure `config.yml` git hooks

### Phase 3: Add DDEV Configuration
1. Create `.ddev/config.yaml`
2. Set PHP/database versions to match Commerce Kickstart
3. Add optional helper commands

### Phase 4: Add Codespaces Configuration
1. Create `.devcontainer/devcontainer.json`
2. Create `.devcontainer/docker-compose.yml`
3. Configure VS Code extensions

### Phase 5: GitHub Actions
1. Add `.github/workflows/test.yml`
2. Optional: Add deployment workflows

### Phase 6: Documentation
1. Write comprehensive README.md
2. Add `.devpanel/readme.md`
3. Update `.env.example`

### Phase 7: Testing & Refinement
1. Test deployment in all three environments
2. Verify manual installation works
3. Ensure demo content appears
4. Check script permissions

## Key Customizations for Commerce Kickstart

- Ensure Commerce modules in composer.json
- Verify payment gateway test mode configured
- Check Commerce demo content profile exists
- Test product catalog, cart, checkout functionality

## Success Criteria

1. User can deploy to devPanel in under 3 minutes
2. User can deploy locally with DDEV in under 5 minutes
3. User can deploy to Codespaces in under 2 minutes
4. Manual Drupal installation works in all environments
5. Commerce Kickstart profile appears during installation
6. Full demo store content loads after installation
7. All environments have matching PHP/database versions
8. Documentation is clear and complete

## Future Enhancements

- Optional quickstart mode with pre-installed database dump
- Additional GitHub Actions for automated testing
- Integration with other devPanel features
- Support for different Commerce Kickstart versions
