<?php

/**
 * @file
 * devPanel-specific Drupal settings.
 */

// Database configuration from environment variables
$databases['default']['default'] = [
  'database' => getenv('DP_DATABASE_NAME') ?: 'drupal',
  'username' => getenv('DP_DATABASE_USER') ?: 'drupal',
  'password' => getenv('DP_DATABASE_PASS') ?: 'drupal',
  'host' => getenv('DP_DATABASE_HOST') ?: 'localhost',
  'port' => getenv('DP_DATABASE_PORT') ?: '3306',
  'driver' => 'mysql',
  'prefix' => '',
  'isolation_level' => 'READ COMMITTED',
];

// Hash salt for security
$salt_file = dirname(__DIR__) . '/.devpanel/salt.txt';
if (file_exists($salt_file)) {
  $settings['hash_salt'] = trim(file_get_contents($salt_file));
}

// Configuration sync directory
$settings['config_sync_directory'] = '../config/sync';

// Private file path
$settings['file_private_path'] = '../private';

// Trusted host patterns
$hostname = getenv('DP_HOSTNAME') ?: '.*';
$settings['trusted_host_patterns'] = [$hostname];

// Enable testing package manager
$settings['package_manager_enabled'] = TRUE;

// Skip file permissions hardening for devPanel
$settings['skip_permissions_hardening'] = TRUE;
