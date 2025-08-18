<?php

/**
 * Wainwright CasinoDog Installer Configuration
 * 
 * This file contains configuration options for the unified installer
 */

return [
    // Repository configurations
    'repositories' => [
        'casinodog_dev' => 'https://github.com/four-by-two/casinodog-dev.git',
        'casinodog_slim' => 'https://github.com/four-by-two/casinodog-slim.git',
    ],

    // System requirements
    'requirements' => [
        'php_version' => '8.1',
        'extensions' => [
            'bcmath',
            'curl',
            'gd',
            'intl',
            'json',
            'mbstring',
            'mysql',
            'opcache',
            'pgsql',
            'readline',
            'redis',
            'soap',
            'sqlite3',
            'xml',
            'zip',
        ],
        'services' => [
            'nginx',
            'postgresql',
            'redis-server',
            'supervisor',
        ],
    ],

    // Default environment variables
    'environment' => [
        'APP_NAME' => 'CasinoDog',
        'APP_ENV' => 'production',
        'APP_DEBUG' => false,
        'APP_TIMEZONE' => 'UTC',
        'BROADCAST_DRIVER' => 'redis',
        'QUEUE_CONNECTION' => 'redis',
        'SESSION_DRIVER' => 'database',
        'CACHE_DRIVER' => 'redis',
        'REDIS_CLIENT' => 'predis',
        'REDIS_PORT' => 6379,
        'REDIS_PASSWORD' => null,
        'WAINWRIGHT_CASINODOG_PANEL_ALLOWED_IP_LIST' => '127.0.0.1',
        'WAINWRIGHT_CASINODOG_CORSPROXY' => 'https://wainwrighted.herokuapp.com/',
        'WAINWRIGHT_CASINODOG_TESTINGCONTROLLER' => 0,
        'WAINWRIGHT_CASINODOG_PROXY_GETDEMOLINK' => 1,
        'WAINWRIGHT_CASINODOG_PROXY_GETGAMELIST' => 1,
        'WAINWRIGHT_CASINODOG_INSTALLABLE' => 0,
        'WAINWRIGHT_CASINODOG_MASTER_IP' => '127.0.0.1',
    ],

    // Database configuration
    'database' => [
        'default_connection' => 'pgsql',
        'connections' => [
            'pgsql' => [
                'driver' => 'pgsql',
                'host' => 'localhost',
                'port' => '5432',
                'database' => 'casinodog',
                'username' => 'casinodog',
                'charset' => 'utf8',
                'prefix' => '',
                'schema' => 'public',
                'sslmode' => 'prefer',
            ],
            'mysql' => [
                'driver' => 'mysql',
                'host' => 'localhost',
                'port' => '3306',
                'database' => 'casinodog',
                'username' => 'casinodog',
                'charset' => 'utf8mb4',
                'collation' => 'utf8mb4_unicode_ci',
                'prefix' => '',
            ],
        ],
    ],

    // Nginx configuration template
    'nginx' => [
        'template_path' => __DIR__ . '/nginx-site.conf.template',
        'ssl_protocols' => 'TLSv1.2 TLSv1.3',
        'ssl_ciphers' => 'ECDHE-ECDSA-AES128-GCM-SHA256:ECDHE-RSA-AES128-GCM-SHA256:ECDHE-ECDSA-AES256-GCM-SHA384:ECDHE-RSA-AES256-GCM-SHA384',
    ],

    // Supervisor configuration
    'supervisor' => [
        'worker_processes' => 4,
        'worker_timeout' => 90,
        'worker_tries' => 3,
        'worker_sleep' => 3,
    ],

    // CasinoDog specific configuration
    'casinodog' => [
        'admin_path' => '/allseeingdavid',
        'websocket_port' => 8080,
        'default_game_providers' => [
            'pragmaticplay',
            'netent',
            'hacksaw',
            'betsoft',
            'habanero',
            'playson',
            'redtiger',
            'relaxgaming',
            'stakelogic',
            'mascot',
        ],
        'security_salt_length' => 64,
    ],

    // Installation paths
    'paths' => [
        'install_directory' => '/var/www/casinodog',
        'wainwright_directory' => '.wainwright',
        'nginx_sites_available' => '/etc/nginx/sites-available',
        'nginx_sites_enabled' => '/etc/nginx/sites-enabled',
        'supervisor_conf' => '/etc/supervisor/conf.d',
        'php_fpm_pool' => '/etc/php/8.1/fpm/pool.d',
    ],

    // Logging configuration
    'logging' => [
        'install_log' => '/var/log/casinodog-installer.log',
        'error_log' => '/var/log/casinodog-installer-error.log',
        'laravel_log' => 'storage/logs/laravel.log',
        'worker_log' => 'storage/logs/worker.log',
    ],

    // Post-installation commands
    'post_install_commands' => [
        'php artisan config:cache',
        'php artisan route:cache',
        'php artisan view:cache',
        'php artisan migrate --force',
        'php artisan casino-dog:install',
        'composer dump-autoload --optimize',
    ],
];
