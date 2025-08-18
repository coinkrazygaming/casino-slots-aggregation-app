# Wainwright CasinoDog Unified Installer

This unified installer combines the functionality of the original Wainwright installer with enhanced features specifically designed for your casino slots aggregation project.

## Overview

The installer automates the complete setup of:
- **System dependencies** (Nginx, PHP 8.1, PostgreSQL, Redis, Node.js)
- **CasinoDog Laravel application** with all game providers
- **SSL certificate configuration** 
- **Database setup and migrations**
- **Queue workers with Supervisor**
- **Production optimization**

## Prerequisites

### System Requirements
- **Operating System**: Ubuntu 18.04+ or Debian 9+
- **Root Access**: Required for system package installation
- **Memory**: Minimum 2GB RAM (4GB recommended)
- **Storage**: Minimum 10GB available space
- **Network**: Internet connection for downloading packages

### Before Installation
1. **Domain Setup**: Ensure your domain points to the server IP
2. **SSL Certificates**: Prepare your SSL certificate files:
   - `cert.crt` - SSL certificate
   - `private.key` - Private key
3. **Firewall**: Ensure ports 80, 443, and 22 are accessible

## Quick Installation

### 1. Download the Installer
```bash
wget https://raw.githubusercontent.com/your-repo/wainwright-casinodog-installer.sh
chmod +x wainwright-casinodog-installer.sh
```

### 2. Run the Installer
```bash
sudo ./wainwright-casinodog-installer.sh
```

### 3. Follow the Interactive Setup
The installer will prompt you for:
- **Domain name** (e.g., casino.example.com)
- **Installation directory** (default: casinodog)
- **Confirmation** to proceed

## Installation Process

The installer performs these steps automatically:

### 1. System Preparation
- Updates system packages
- Installs essential dependencies
- Detects OS version and compatibility

### 2. Web Server Setup
- Installs and configures Nginx
- Creates optimized virtual host configuration
- Sets up SSL/TLS with modern security settings
- Configures WebSocket support for real-time features

### 3. PHP Environment
- Installs PHP 8.1 with all required extensions:
  - bcmath, curl, gd, intl, json, mbstring
  - mysql, opcache, pgsql, redis, sqlite3
  - xml, zip, soap, readline
- Optimizes PHP-FPM configuration
- Sets appropriate memory limits and timeouts

### 4. Database Setup
- Installs PostgreSQL server
- Creates `casinodog` database and user
- Configures secure access permissions

### 5. Caching and Queues
- Installs Redis server
- Configures Redis for caching and session storage
- Sets up queue system integration

### 6. Application Deployment
- Clones CasinoDog repositories
- Installs Composer dependencies
- Configures environment variables
- Runs database migrations
- Installs CasinoDog package

### 7. Production Optimization
- Sets up Supervisor for queue workers
- Configures Laravel scheduler
- Optimizes autoloader and caches
- Sets proper file permissions

## Post-Installation

### Access Your Installation
- **Main Site**: `https://yourdomain.com`
- **Admin Panel**: `https://yourdomain.com/allseeingdavid`
- **Admin Credentials**: Provided during installation

### Service Management
```bash
# Restart web services
systemctl restart nginx php8.1-fpm

# Check service status
systemctl status nginx php8.1-fpm postgresql redis-server

# View application logs
tail -f /var/www/casinodog/storage/logs/laravel.log

# Monitor queue workers
supervisorctl status casinodog-worker:*
```

### Configuration Files

#### Application Configuration
- **Environment**: `/var/www/casinodog/.env`
- **CasinoDog Config**: `/var/www/casinodog/config/casinodog.php`

#### System Configuration
- **Nginx**: `/etc/nginx/sites-available/yourdomain.com`
- **PHP-FPM**: `/etc/php/8.1/fpm/pool.d/www.conf`
- **Supervisor**: `/etc/supervisor/conf.d/casinodog-worker.conf`

## Game Providers

The installation includes these game providers by default:
- **Pragmatic Play**
- **NetEnt**
- **Hacksaw Gaming**
- **Betsoft**
- **Habanero**
- **Playson**
- **Red Tiger**
- **Relax Gaming**
- **Stakelogic**
- **Mascot Gaming**

### Adding More Providers
```bash
cd /var/www/casinodog
php artisan casinodog:restore-default-gameslist {provider_name} upsert
```

## SSL Certificate Management

### Using Your Own Certificates
1. Place your certificates in the installation directory:
   ```bash
   cp your-cert.crt /var/www/casinodog/cert.crt
   cp your-private.key /var/www/casinodog/private.key
   ```

2. Restart Nginx:
   ```bash
   systemctl restart nginx
   ```

### Let's Encrypt (Recommended for Production)
```bash
# Install Certbot
apt-get install certbot python3-certbot-nginx

# Obtain certificate
certbot --nginx -d yourdomain.com

# Auto-renewal is configured automatically
```

## Troubleshooting

### Common Issues

#### Installation Fails
1. **Check system requirements** - Ensure Ubuntu/Debian with root access
2. **Verify internet connection** - Required for downloading packages
3. **Check disk space** - Minimum 10GB free space needed
4. **Review logs** - Check `/var/log/casinodog-installer.log`

#### SSL Certificate Errors
1. **Verify certificate files** exist and are readable
2. **Check domain configuration** in Nginx
3. **Test SSL configuration**:
   ```bash
   nginx -t
   systemctl reload nginx
   ```

#### Database Connection Issues
1. **Check PostgreSQL status**:
   ```bash
   systemctl status postgresql
   ```
2. **Verify database credentials** in `.env` file
3. **Test database connection**:
   ```bash
   cd /var/www/casinodog
   php artisan tinker
   DB::connection()->getPdo();
   ```

#### Queue Workers Not Processing
1. **Check Supervisor status**:
   ```bash
   supervisorctl status casinodog-worker:*
   ```
2. **Restart workers if needed**:
   ```bash
   supervisorctl restart casinodog-worker:*
   ```
3. **Check worker logs**:
   ```bash
   tail -f /var/www/casinodog/storage/logs/worker.log
   ```

#### Performance Issues
1. **Enable OPcache** - Should be enabled by default
2. **Configure Redis memory**:
   ```bash
   redis-cli config set maxmemory 256mb
   redis-cli config set maxmemory-policy allkeys-lru
   ```
3. **Optimize Laravel caches**:
   ```bash
   cd /var/www/casinodog
   php artisan config:cache
   php artisan route:cache
   php artisan view:cache
   ```

### Log Files
- **Installation Log**: `/var/log/casinodog-installer.log`
- **Laravel Log**: `/var/www/casinodog/storage/logs/laravel.log`
- **Nginx Access**: `/var/log/nginx/access.log`
- **Nginx Error**: `/var/log/nginx/error.log`
- **PHP-FPM Error**: `/var/log/php8.1-fpm.log`

### Getting Help
1. **Check Documentation**: Review Laravel and CasinoDog documentation
2. **Community Support**: Join the CasinoDog community forums
3. **Professional Support**: Contact Wainwright support team

## Advanced Configuration

### Custom Environment Variables
Edit `/var/www/casinodog/.env` to customize:
```bash
# Game provider settings
WAINWRIGHT_CASINODOG_PROXY_GETDEMOLINK=1
WAINWRIGHT_CASINODOG_PROXY_GETGAMELIST=1

# Security settings
WAINWRIGHT_CASINODOG_PANEL_ALLOWED_IP_LIST='127.0.0.1,your.office.ip'

# Performance settings
REDIS_CLIENT=predis
QUEUE_CONNECTION=redis
CACHE_DRIVER=redis
```

### Database Optimization
For high-traffic installations:
```sql
-- Connect to PostgreSQL
sudo -u postgres psql casinodog

-- Optimize for performance
ALTER SYSTEM SET shared_buffers = '256MB';
ALTER SYSTEM SET effective_cache_size = '1GB';
ALTER SYSTEM SET random_page_cost = 1.1;
SELECT pg_reload_conf();
```

### Load Balancing
For multiple server deployments:
1. **Separate database server**
2. **Redis cluster**
3. **Multiple application servers** behind load balancer
4. **Shared storage** for uploads and sessions

## Security Best Practices

### Firewall Configuration
```bash
# Install UFW
apt-get install ufw

# Configure firewall
ufw default deny incoming
ufw default allow outgoing
ufw allow ssh
ufw allow 'Nginx Full'
ufw enable
```

### Regular Maintenance
```bash
# Update system packages monthly
apt-get update && apt-get upgrade

# Update Composer dependencies
cd /var/www/casinodog
composer update

# Clear expired sessions and logs
php artisan session:clear
find storage/logs -name "*.log" -mtime +30 -delete
```

### Backup Strategy
```bash
# Database backup
pg_dump -U casinodog -h localhost casinodog > backup_$(date +%Y%m%d).sql

# Application files backup
tar -czf casinodog_backup_$(date +%Y%m%d).tar.gz /var/www/casinodog

# Automated backups with cron
echo "0 2 * * * root /usr/local/bin/backup-casinodog.sh" >> /etc/crontab
```

## License
This installer is provided under the MIT license. CasinoDog software licensing terms apply to the installed application.
