# Wainwright CasinoDog Unified Installer

## Quick Start

The unified installer integrates the original Wainwright installer with your casino slots aggregation project, providing a complete automated setup for production deployment.

### Usage

1. **Make the installer executable**:
   ```bash
   chmod +x wainwright-casinodog-installer.sh
   ```

2. **Run with root privileges**:
   ```bash
   sudo ./wainwright-casinodog-installer.sh
   ```

3. **Follow the interactive prompts** for domain and configuration

## What's Integrated

### From Original Wainwright Installer
- ✅ **System Dependencies**: Nginx, PHP 8.1, Redis installation
- ✅ **Domain Configuration**: Automatic Nginx virtual host setup
- ✅ **SSL Certificate Handling**: Support for custom certificates + self-signed fallback
- ✅ **Laravel Application**: CasinoDog package installation and configuration

### Enhanced Features for Casino Project
- ✅ **PostgreSQL Database**: Optimized for casino data with automatic setup
- ✅ **Game Provider Integration**: Pre-configured support for 10+ game providers
- ✅ **Queue Worker Management**: Supervisor configuration for background jobs
- ✅ **WebSocket Support**: Real-time communication for casino features
- ✅ **Production Optimization**: Caching, autoloader optimization, security hardening
- ✅ **Monitoring & Logging**: Comprehensive logging and error tracking setup

## File Structure

```
├── wainwright-casinodog-installer.sh    # Main installer script
├── installer-config.php                 # Configuration definitions
├── install-helper.php                   # Laravel-specific helper functions
├── INSTALLATION.md                      # Comprehensive documentation
└── README-INSTALLER.md                  # This file
```

## Integration Points with Existing Project

### CasinoDog Slim Package (`archive/casinodog-slim/`)
- ✅ Automatically installs and configures the package
- ✅ Publishes migrations and configuration files
- ✅ Sets up all game provider controllers

### Game Server (`gameserver/`)
- ✅ Uses the same Lumen foundation
- ✅ Integrates existing game provider implementations
- ✅ Maintains WebSocket and API compatibility

### Docker Alternative
- ✅ Provides bare-metal installation alternative to Docker setup
- ✅ Better performance for high-traffic casino applications
- ✅ Easier SSL certificate management and domain configuration

## Key Features

### 🔧 **System Setup**
- Ubuntu/Debian compatibility detection
- Automatic package repository management
- PHP 8.1 with all required extensions
- PostgreSQL with optimized configuration
- Redis with session and cache support

### 🌐 **Web Server**
- Nginx with SSL/TLS modern configuration
- HTTP/2 support for improved performance
- Security headers (HSTS, X-Frame-Options, etc.)
- WebSocket proxy for real-time casino features

### 🎰 **Casino Integration**
- Support for all major game providers:
  - Pragmatic Play, NetEnt, Hacksaw Gaming
  - Betsoft, Habanero, Playson, Red Tiger
  - Relax Gaming, Stakelogic, Mascot Gaming
- Automatic game list imports
- Session management and proxy configuration
- Real-money and demo mode support

### 🔐 **Security**
- SSL certificate validation and installation
- Database user privilege separation
- Secure environment variable management
- Firewall-ready configuration

### 📊 **Monitoring**
- Supervisor for queue worker management
- Comprehensive logging system
- Laravel scheduler integration
- Performance optimization caches

## Command Line Options

The installer supports command-line arguments for automation:

```bash
# Interactive mode (default)
sudo ./wainwright-casinodog-installer.sh

# With domain pre-specified
sudo ./wainwright-casinodog-installer.sh yourdomain.com

# Fully automated with all parameters
sudo ./wainwright-casinodog-installer.sh \
    yourdomain.com \
    /var/www/mycasino \
    https://yourdomain.com
```

## Environment Configuration

After installation, key configuration files:

- **`.env`** - Laravel application environment
- **`config/casinodog.php`** - Game provider settings
- **`/etc/nginx/sites-available/yourdomain.com`** - Web server config
- **`/etc/supervisor/conf.d/casinodog-worker.conf`** - Queue workers

## Testing the Installation

```bash
# Test web server
curl -I https://yourdomain.com

# Test database connection
cd /var/www/casinodog && php artisan tinker
DB::connection()->getPdo();

# Test queue workers
supervisorctl status casinodog-worker:*

# Test game provider APIs
php artisan casino-dog:control test-providers
```

## Backup and Maintenance

### Automated Backup Script
```bash
#!/bin/bash
# Create automated backup script
cat > /usr/local/bin/backup-casinodog.sh << 'EOF'
#!/bin/bash
BACKUP_DIR="/var/backups/casinodog"
DATE=$(date +%Y%m%d_%H%M%S)

mkdir -p $BACKUP_DIR

# Database backup
pg_dump -U casinodog casinodog > $BACKUP_DIR/database_$DATE.sql

# Application backup
tar -czf $BACKUP_DIR/application_$DATE.tar.gz /var/www/casinodog

# Keep only last 30 days
find $BACKUP_DIR -name "*.sql" -mtime +30 -delete
find $BACKUP_DIR -name "*.tar.gz" -mtime +30 -delete
EOF

chmod +x /usr/local/bin/backup-casinodog.sh

# Add to crontab for daily backups
echo "0 2 * * * root /usr/local/bin/backup-casinodog.sh" >> /etc/crontab
```

## Troubleshooting

### Installation Logs
```bash
# View installation progress
tail -f /var/log/casinodog-installer.log

# Check for errors
grep ERROR /var/log/casinodog-installer.log
```

### Service Status
```bash
# Check all services
systemctl status nginx php8.1-fpm postgresql redis-server supervisor

# Restart if needed
systemctl restart nginx php8.1-fpm
```

### Application Health
```bash
cd /var/www/casinodog

# Clear caches
php artisan cache:clear
php artisan config:clear
php artisan route:clear

# Re-optimize
php artisan config:cache
php artisan route:cache
php artisan view:cache
```

## Support

For issues specific to the installer integration:
1. Check the comprehensive [INSTALLATION.md](INSTALLATION.md) documentation
2. Review logs in `/var/log/casinodog-installer.log`
3. Ensure all prerequisites are met
4. Test individual components (database, web server, application)

For CasinoDog-specific issues:
- Refer to the original CasinoDog documentation
- Check the Wainwright community resources
- Contact support through appropriate channels
