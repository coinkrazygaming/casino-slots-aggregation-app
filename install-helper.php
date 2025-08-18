<?php

/**
 * Wainwright CasinoDog Installation Helper
 * 
 * PHP helper script for Laravel-specific installation tasks
 */

class CasinoDogInstallHelper
{
    private $config;
    private $installPath;
    private $logFile;

    public function __construct($installPath = '/var/www/casinodog')
    {
        $this->installPath = $installPath;
        $this->config = include __DIR__ . '/installer-config.php';
        $this->logFile = $this->config['logging']['install_log'];
    }

    /**
     * Log message to installation log
     */
    private function log($message, $level = 'INFO')
    {
        $timestamp = date('Y-m-d H:i:s');
        $logEntry = "[$timestamp] [$level] $message" . PHP_EOL;
        file_put_contents($this->logFile, $logEntry, FILE_APPEND | LOCK_EX);
        echo $logEntry;
    }

    /**
     * Generate a random security salt
     */
    public function generateSecuritySalt($length = 64)
    {
        $characters = '0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ';
        $salt = '';
        for ($i = 0; $i < $length; $i++) {
            $salt .= $characters[random_int(0, strlen($characters) - 1)];
        }
        return $salt;
    }

    /**
     * Update environment file with configuration
     */
    public function updateEnvironmentFile($domain, $appUrl)
    {
        $this->log("Updating environment configuration...");
        
        $envPath = $this->installPath . '/.env';
        
        if (!file_exists($envPath)) {
            $this->log("Creating .env file from .env.example", 'WARNING');
            copy($this->installPath . '/.env.example', $envPath);
        }

        $envContent = file_get_contents($envPath);
        
        // Generate security salt
        $securitySalt = $this->generateSecuritySalt($this->config['casinodog']['security_salt_length']);
        
        // Environment variables to update
        $envUpdates = [
            'APP_URL' => $appUrl,
            'APP_ENV' => $this->config['environment']['APP_ENV'],
            'APP_DEBUG' => $this->config['environment']['APP_DEBUG'] ? 'true' : 'false',
            'WAINWRIGHT_CASINODOG_DOMAIN' => "\"$appUrl\"",
            'WAINWRIGHT_CASINODOG_WILDCARD' => "\".{$domain}\"",
            'WAINWRIGHT_CASINODOG_SECURITY_SALT' => $securitySalt,
            'DB_CONNECTION' => $this->config['database']['default_connection'],
            'DB_HOST' => $this->config['database']['connections']['pgsql']['host'],
            'DB_PORT' => $this->config['database']['connections']['pgsql']['port'],
            'DB_DATABASE' => $this->config['database']['connections']['pgsql']['database'],
            'DB_USERNAME' => $this->config['database']['connections']['pgsql']['username'],
            'REDIS_HOST' => 'localhost',
            'REDIS_PORT' => $this->config['environment']['REDIS_PORT'],
            'REDIS_SCHEME' => 'tcp',
            'CACHE_DRIVER' => $this->config['environment']['CACHE_DRIVER'],
            'QUEUE_CONNECTION' => $this->config['environment']['QUEUE_CONNECTION'],
            'SESSION_DRIVER' => $this->config['environment']['SESSION_DRIVER'],
        ];

        foreach ($envUpdates as $key => $value) {
            $pattern = "/^{$key}=.*/m";
            $replacement = "{$key}={$value}";
            
            if (preg_match($pattern, $envContent)) {
                $envContent = preg_replace($pattern, $replacement, $envContent);
            } else {
                $envContent .= "\n{$replacement}";
            }
        }

        file_put_contents($envPath, $envContent);
        $this->log("Environment file updated successfully");
    }

    /**
     * Setup database connection and create database if needed
     */
    public function setupDatabase($dbPassword)
    {
        $this->log("Setting up database...");
        
        $envPath = $this->installPath . '/.env';
        $envContent = file_get_contents($envPath);
        
        // Update database password
        $pattern = "/^DB_PASSWORD=.*/m";
        $replacement = "DB_PASSWORD={$dbPassword}";
        
        if (preg_match($pattern, $envContent)) {
            $envContent = preg_replace($pattern, $replacement, $envContent);
        } else {
            $envContent .= "\nDB_PASSWORD={$dbPassword}";
        }
        
        file_put_contents($envPath, $envContent);
        $this->log("Database configuration updated");
    }

    /**
     * Run Laravel artisan commands
     */
    public function runArtisanCommands()
    {
        $this->log("Running Laravel setup commands...");
        
        $commands = [
            'key:generate --force',
            'jwt:secret --force',
            'config:cache',
            'migrate --force',
            'vendor:publish --tag=casino-dog-config --force',
            'vendor:publish --tag=casino-dog-migrations --force',
        ];

        foreach ($commands as $command) {
            $this->log("Running: php artisan {$command}");
            $output = $this->runCommand("cd {$this->installPath} && php artisan {$command}");
            
            if ($output['exit_code'] !== 0) {
                $this->log("Error running artisan {$command}: " . $output['error'], 'ERROR');
                throw new Exception("Failed to run artisan command: {$command}");
            }
        }
        
        $this->log("Laravel setup commands completed successfully");
    }

    /**
     * Install CasinoDog package
     */
    public function installCasinoDogPackage()
    {
        $this->log("Installing CasinoDog package...");
        
        $output = $this->runCommand("cd {$this->installPath} && php artisan casino-dog:install");
        
        if ($output['exit_code'] !== 0) {
            $this->log("Error installing CasinoDog package: " . $output['error'], 'ERROR');
            throw new Exception("Failed to install CasinoDog package");
        }
        
        $this->log("CasinoDog package installed successfully");
    }

    /**
     * Create admin user
     */
    public function createAdminUser($username = 'admin', $email = 'admin@localhost', $password = null)
    {
        $this->log("Creating admin user...");
        
        if (!$password) {
            $password = $this->generateSecuritySalt(16);
            $this->log("Generated admin password: {$password}", 'WARNING');
        }
        
        $output = $this->runCommand("cd {$this->installPath} && php artisan casino-dog:control create-admin");
        
        if ($output['exit_code'] !== 0) {
            $this->log("Error creating admin user: " . $output['error'], 'ERROR');
            throw new Exception("Failed to create admin user");
        }
        
        $this->log("Admin user created successfully");
        return $password;
    }

    /**
     * Setup default game providers
     */
    public function setupGameProviders()
    {
        $this->log("Setting up default game providers...");
        
        $providers = $this->config['casinodog']['default_game_providers'];
        
        foreach ($providers as $provider) {
            $this->log("Setting up provider: {$provider}");
            $output = $this->runCommand("cd {$this->installPath} && php artisan casinodog:restore-default-gameslist {$provider} upsert");
            
            if ($output['exit_code'] !== 0) {
                $this->log("Warning: Could not setup provider {$provider}: " . $output['error'], 'WARNING');
            }
        }
        
        $this->log("Game providers setup completed");
    }

    /**
     * Optimize application for production
     */
    public function optimizeForProduction()
    {
        $this->log("Optimizing application for production...");
        
        $commands = [
            'config:cache',
            'route:cache',
            'view:cache',
        ];

        foreach ($commands as $command) {
            $this->log("Running optimization: php artisan {$command}");
            $output = $this->runCommand("cd {$this->installPath} && php artisan {$command}");
            
            if ($output['exit_code'] !== 0) {
                $this->log("Warning: Optimization command failed: {$command}", 'WARNING');
            }
        }
        
        // Optimize Composer autoloader
        $output = $this->runCommand("cd {$this->installPath} && composer dump-autoload --optimize --no-dev");
        if ($output['exit_code'] !== 0) {
            $this->log("Warning: Could not optimize Composer autoloader", 'WARNING');
        }
        
        $this->log("Production optimization completed");
    }

    /**
     * Run system command and capture output
     */
    private function runCommand($command)
    {
        $output = [];
        $exitCode = 0;
        
        exec($command . ' 2>&1', $output, $exitCode);
        
        return [
            'output' => implode("\n", $output),
            'error' => $exitCode !== 0 ? implode("\n", $output) : '',
            'exit_code' => $exitCode,
        ];
    }

    /**
     * Validate installation
     */
    public function validateInstallation()
    {
        $this->log("Validating installation...");
        
        $checks = [
            'env_file' => file_exists($this->installPath . '/.env'),
            'vendor_dir' => is_dir($this->installPath . '/vendor'),
            'storage_writable' => is_writable($this->installPath . '/storage'),
            'bootstrap_cache_writable' => is_writable($this->installPath . '/bootstrap/cache'),
        ];

        $allPassed = true;
        foreach ($checks as $check => $passed) {
            if ($passed) {
                $this->log("✓ {$check}");
            } else {
                $this->log("✗ {$check}", 'ERROR');
                $allPassed = false;
            }
        }

        if ($allPassed) {
            $this->log("Installation validation passed");
        } else {
            throw new Exception("Installation validation failed");
        }
    }

    /**
     * Complete installation process
     */
    public function completeInstallation($domain, $appUrl, $dbPassword, $adminPassword = null)
    {
        try {
            $this->updateEnvironmentFile($domain, $appUrl);
            $this->setupDatabase($dbPassword);
            $this->runArtisanCommands();
            $this->installCasinoDogPackage();
            $adminPass = $this->createAdminUser('admin', 'admin@localhost', $adminPassword);
            $this->setupGameProviders();
            $this->optimizeForProduction();
            $this->validateInstallation();
            
            $this->log("CasinoDog installation completed successfully!");
            return [
                'success' => true,
                'admin_password' => $adminPass,
                'admin_url' => $appUrl . $this->config['casinodog']['admin_path'],
            ];
            
        } catch (Exception $e) {
            $this->log("Installation failed: " . $e->getMessage(), 'ERROR');
            return [
                'success' => false,
                'error' => $e->getMessage(),
            ];
        }
    }
}

// CLI usage
if (php_sapi_name() === 'cli' && isset($argv)) {
    $installPath = $argv[1] ?? '/var/www/casinodog';
    $domain = $argv[2] ?? 'localhost';
    $appUrl = $argv[3] ?? 'https://localhost';
    $dbPassword = $argv[4] ?? 'casinodog_password_' . time();
    $adminPassword = $argv[5] ?? null;
    
    $installer = new CasinoDogInstallHelper($installPath);
    $result = $installer->completeInstallation($domain, $appUrl, $dbPassword, $adminPassword);
    
    if ($result['success']) {
        echo "Installation completed successfully!\n";
        echo "Admin URL: " . $result['admin_url'] . "\n";
        echo "Admin Password: " . $result['admin_password'] . "\n";
        exit(0);
    } else {
        echo "Installation failed: " . $result['error'] . "\n";
        exit(1);
    }
}
