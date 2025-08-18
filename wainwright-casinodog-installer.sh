#!/bin/bash

# Wainwright CasinoDog Unified Installer
# Combines Wainwright installer functionality with existing casino project setup
# Compatible with Ubuntu/Debian systems

set -e

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration variables
DOMAIN=""
APP_URL=""
INSTALL_DIR="casinodog"
PHP_VERSION="8.1"
WAINWRIGHT_REPO="https://github.com/four-by-two/casinodog-dev.git"
CASINODOG_SLIM_REPO="https://github.com/four-by-two/casinodog-slim.git"

# Function to print colored output
print_status() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Function to check if running as root
check_root() {
    if [[ $EUID -ne 0 ]]; then
        print_error "This script must be run as root (use sudo)"
        exit 1
    fi
}

# Function to detect OS
detect_os() {
    if [[ -f /etc/os-release ]]; then
        . /etc/os-release
        OS=$NAME
        VER=$VERSION_ID
    else
        print_error "Cannot detect OS version"
        exit 1
    fi
    
    if [[ "$OS" != *"Ubuntu"* ]] && [[ "$OS" != *"Debian"* ]]; then
        print_warning "This installer is designed for Ubuntu/Debian. Proceeding anyway..."
    fi
}

# Function to get user input
get_user_input() {
    echo -e "${BLUE}=== Wainwright CasinoDog Installation Setup ===${NC}"
    echo
    
    read -p "Enter your domain name (e.g., example.com): " DOMAIN
    if [[ -z "$DOMAIN" ]]; then
        print_error "Domain name is required"
        exit 1
    fi
    
    APP_URL="https://$DOMAIN"
    
    read -p "Enter installation directory [$INSTALL_DIR]: " input
    INSTALL_DIR=${input:-$INSTALL_DIR}
    
    echo
    print_status "Configuration:"
    echo "  Domain: $DOMAIN"
    echo "  App URL: $APP_URL"
    echo "  Install Directory: $INSTALL_DIR"
    echo
    
    read -p "Continue with installation? (y/N): " confirm
    if [[ $confirm != [yY] ]]; then
        print_warning "Installation cancelled"
        exit 0
    fi
}

# Function to update system packages
update_system() {
    print_status "Updating system packages..."
    apt-get update -y
    apt-get upgrade -y
}

# Function to install system dependencies
install_system_dependencies() {
    print_status "Installing system dependencies..."
    
    # Install basic dependencies
    apt-get install -y \
        curl \
        wget \
        git \
        unzip \
        software-properties-common \
        apt-transport-https \
        ca-certificates \
        gnupg \
        lsb-release \
        supervisor \
        cron
}

# Function to install Nginx
install_nginx() {
    print_status "Installing and configuring Nginx..."
    
    apt-get install -y nginx
    
    # Create Nginx configuration for the domain
    cat > "/etc/nginx/sites-available/$DOMAIN" << EOF
server {
    listen 80;
    listen [::]:80;
    server_name $DOMAIN www.$DOMAIN;
    return 301 https://\$server_name\$request_uri;
}

server {
    listen 443 ssl http2;
    listen [::]:443 ssl http2;
    server_name $DOMAIN www.$DOMAIN;
    
    root /var/www/$INSTALL_DIR/public;
    index index.php index.html index.htm;
    
    # SSL Configuration
    ssl_certificate /var/www/$INSTALL_DIR/cert.crt;
    ssl_certificate_key /var/www/$INSTALL_DIR/private.key;
    ssl_session_timeout 1d;
    ssl_session_cache shared:SSL:50m;
    ssl_session_tickets off;
    
    # Modern configuration
    ssl_protocols TLSv1.2 TLSv1.3;
    ssl_ciphers ECDHE-ECDSA-AES128-GCM-SHA256:ECDHE-RSA-AES128-GCM-SHA256:ECDHE-ECDSA-AES256-GCM-SHA384:ECDHE-RSA-AES256-GCM-SHA384;
    ssl_prefer_server_ciphers off;
    
    # HSTS
    add_header Strict-Transport-Security "max-age=63072000" always;
    
    # Laravel specific configuration
    location / {
        try_files \$uri \$uri/ /index.php?\$query_string;
    }
    
    location ~ \.php$ {
        fastcgi_pass unix:/var/run/php/php$PHP_VERSION-fpm.sock;
        fastcgi_index index.php;
        fastcgi_param SCRIPT_FILENAME \$realpath_root\$fastcgi_script_name;
        include fastcgi_params;
        
        # Security headers
        add_header X-Content-Type-Options nosniff;
        add_header X-Frame-Options DENY;
        add_header X-XSS-Protection "1; mode=block";
    }
    
    # WebSocket support for casino features
    location /ws {
        proxy_pass http://127.0.0.1:8080;
        proxy_http_version 1.1;
        proxy_set_header Upgrade \$http_upgrade;
        proxy_set_header Connection "upgrade";
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
    }
    
    # Deny access to sensitive files
    location ~ /\.ht {
        deny all;
    }
    
    location ~ /\.env {
        deny all;
    }
    
    location ~ /storage/ {
        deny all;
    }
}
EOF
    
    # Enable the site
    ln -sf "/etc/nginx/sites-available/$DOMAIN" "/etc/nginx/sites-enabled/"
    rm -f /etc/nginx/sites-enabled/default
    
    # Test Nginx configuration
    nginx -t
}

# Function to install PHP
install_php() {
    print_status "Installing PHP $PHP_VERSION and extensions..."
    
    # Add PHP repository
    add-apt-repository ppa:ondrej/php -y
    apt-get update -y
    
    # Install PHP and required extensions
    apt-get install -y \
        php$PHP_VERSION \
        php$PHP_VERSION-fpm \
        php$PHP_VERSION-cli \
        php$PHP_VERSION-common \
        php$PHP_VERSION-curl \
        php$PHP_VERSION-gd \
        php$PHP_VERSION-json \
        php$PHP_VERSION-mbstring \
        php$PHP_VERSION-mysql \
        php$PHP_VERSION-opcache \
        php$PHP_VERSION-pgsql \
        php$PHP_VERSION-readline \
        php$PHP_VERSION-redis \
        php$PHP_VERSION-sqlite3 \
        php$PHP_VERSION-xml \
        php$PHP_VERSION-zip \
        php$PHP_VERSION-bcmath \
        php$PHP_VERSION-intl \
        php$PHP_VERSION-soap
    
    # Configure PHP-FPM
    sed -i 's/;cgi.fix_pathinfo=1/cgi.fix_pathinfo=0/' /etc/php/$PHP_VERSION/fpm/php.ini
    sed -i 's/upload_max_filesize = 2M/upload_max_filesize = 100M/' /etc/php/$PHP_VERSION/fpm/php.ini
    sed -i 's/post_max_size = 8M/post_max_size = 100M/' /etc/php/$PHP_VERSION/fpm/php.ini
    sed -i 's/max_execution_time = 30/max_execution_time = 300/' /etc/php/$PHP_VERSION/fpm/php.ini
    sed -i 's/memory_limit = 128M/memory_limit = 512M/' /etc/php/$PHP_VERSION/fpm/php.ini
}

# Function to install Composer
install_composer() {
    print_status "Installing Composer..."
    
    curl -sS https://getcomposer.org/installer | php -- --install-dir=/usr/local/bin --filename=composer
    chmod +x /usr/local/bin/composer
}

# Function to install Redis
install_redis() {
    print_status "Installing Redis..."
    
    apt-get install -y redis-server
    
    # Configure Redis
    sed -i 's/supervised no/supervised systemd/' /etc/redis/redis.conf
    
    systemctl enable redis-server
    systemctl start redis-server
}

# Function to install PostgreSQL
install_postgresql() {
    print_status "Installing PostgreSQL..."
    
    apt-get install -y postgresql postgresql-contrib
    
    # Start and enable PostgreSQL
    systemctl enable postgresql
    systemctl start postgresql
    
    # Create database and user for CasinoDog
    sudo -u postgres psql << EOF
CREATE DATABASE casinodog;
CREATE USER casinodog WITH ENCRYPTED PASSWORD 'casinodog_password_$(date +%s)';
GRANT ALL PRIVILEGES ON DATABASE casinodog TO casinodog;
\q
EOF
}

# Function to install Node.js (for frontend builds)
install_nodejs() {
    print_status "Installing Node.js..."
    
    curl -fsSL https://deb.nodesource.com/setup_18.x | bash -
    apt-get install -y nodejs
}

# Function to clone and setup application
setup_application() {
    print_status "Setting up CasinoDog application..."
    
    # Create application directory
    mkdir -p "/var/www/$INSTALL_DIR"
    cd "/var/www/$INSTALL_DIR"
    
    # Clone the main Wainwright CasinoDog repository
    print_status "Cloning CasinoDog repository..."
    git clone "$WAINWRIGHT_REPO" .
    
    # Create .wainwright directory for plugins
    mkdir -p .wainwright
    
    # Clone CasinoDog Slim package
    print_status "Cloning CasinoDog Slim package..."
    cd .wainwright
    git clone "$CASINODOG_SLIM_REPO" casinodog-slim
    
    cd "/var/www/$INSTALL_DIR"
    
    # Copy environment file
    cp .env.example .env
    
    # Update environment configuration
    sed -i "s|APP_URL=.*|APP_URL=$APP_URL|" .env
    sed -i "s|APP_ENV=.*|APP_ENV=production|" .env
    sed -i "s|APP_DEBUG=.*|APP_DEBUG=false|" .env
    sed -i "s|WAINWRIGHT_CASINODOG_DOMAIN=.*|WAINWRIGHT_CASINODOG_DOMAIN=\"$APP_URL\"|" .env
    sed -i "s|WAINWRIGHT_CASINODOG_WILDCARD=.*|WAINWRIGHT_CASINODOG_WILDCARD=\".$DOMAIN\"|" .env
    
    # Set database configuration
    sed -i "s|DB_CONNECTION=.*|DB_CONNECTION=pgsql|" .env
    sed -i "s|DB_HOST=.*|DB_HOST=localhost|" .env
    sed -i "s|DB_PORT=.*|DB_PORT=5432|" .env
    sed -i "s|DB_DATABASE=.*|DB_DATABASE=casinodog|" .env
    sed -i "s|DB_USERNAME=.*|DB_USERNAME=casinodog|" .env
    
    # Set Redis configuration
    sed -i "s|REDIS_HOST=.*|REDIS_HOST=localhost|" .env
    sed -i "s|REDIS_SCHEME=.*|REDIS_SCHEME=tcp|" .env
}

# Function to install application dependencies
install_dependencies() {
    print_status "Installing application dependencies..."
    
    cd "/var/www/$INSTALL_DIR"
    
    # Install Composer dependencies
    composer install --no-dev --optimize-autoloader --no-cache --no-ansi --ignore-platform-reqs
    
    # Generate application key
    php artisan key:generate
    
    # Generate JWT secret
    php artisan jwt:secret
    
    # Install CasinoDog package
    print_status "Installing CasinoDog package..."
    php artisan casino-dog:install
}

# Function to setup database
setup_database() {
    print_status "Setting up database..."
    
    cd "/var/www/$INSTALL_DIR"
    
    # Run migrations
    php artisan migrate --force
    
    # Publish CasinoDog configurations
    php artisan vendor:publish --tag=casino-dog-config --force
    php artisan vendor:publish --tag=casino-dog-migrations --force
    
    # Create admin user
    print_status "Creating admin user..."
    php artisan casino-dog:control create-admin
}

# Function to setup supervisor for queue workers
setup_supervisor() {
    print_status "Setting up Supervisor for queue workers..."
    
    cat > "/etc/supervisor/conf.d/casinodog-worker.conf" << EOF
[program:casinodog-worker]
process_name=%(program_name)s_%(process_num)02d
command=php /var/www/$INSTALL_DIR/artisan queue:work --sleep=3 --tries=3 --timeout=90
autostart=true
autorestart=true
stopasgroup=true
killasgroup=true
user=www-data
numprocs=4
redirect_stderr=true
stdout_logfile=/var/www/$INSTALL_DIR/storage/logs/worker.log
stopwaitsecs=3600
EOF
    
    supervisorctl reread
    supervisorctl update
    supervisorctl start casinodog-worker:*
}

# Function to set proper permissions
set_permissions() {
    print_status "Setting proper file permissions..."
    
    cd "/var/www/$INSTALL_DIR"
    
    # Set ownership
    chown -R www-data:www-data .
    
    # Set directory permissions
    find . -type d -exec chmod 755 {} \;
    
    # Set file permissions
    find . -type f -exec chmod 644 {} \;
    
    # Set executable permissions for artisan
    chmod +x artisan
    
    # Set writable permissions for Laravel directories
    chmod -R 775 storage bootstrap/cache
}

# Function to check SSL certificates
check_ssl_certificates() {
    print_status "Checking SSL certificates..."
    
    if [[ ! -f "/var/www/$INSTALL_DIR/cert.crt" ]] || [[ ! -f "/var/www/$INSTALL_DIR/private.key" ]]; then
        print_warning "SSL certificates not found!"
        print_warning "Please place your SSL certificate as 'cert.crt' and private key as 'private.key'"
        print_warning "in the /var/www/$INSTALL_DIR directory"
        
        # Create self-signed certificate for testing
        print_status "Creating self-signed certificate for testing..."
        openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
            -keyout "/var/www/$INSTALL_DIR/private.key" \
            -out "/var/www/$INSTALL_DIR/cert.crt" \
            -subj "/C=US/ST=State/L=City/O=Organization/CN=$DOMAIN"
    fi
}

# Function to start services
start_services() {
    print_status "Starting services..."
    
    systemctl enable nginx php$PHP_VERSION-fpm redis-server postgresql supervisor
    systemctl restart nginx php$PHP_VERSION-fpm redis-server supervisor
}

# Function to run post-installation tasks
post_installation() {
    print_status "Running post-installation tasks..."
    
    cd "/var/www/$INSTALL_DIR"
    
    # Clear caches
    php artisan config:cache
    php artisan route:cache
    php artisan view:cache
    
    # Optimize autoloader
    composer dump-autoload --optimize
    
    # Set up cron job for Laravel scheduler
    (crontab -l 2>/dev/null; echo "* * * * * cd /var/www/$INSTALL_DIR && php artisan schedule:run >> /dev/null 2>&1") | crontab -
}

# Function to display final information
display_final_info() {
    echo
    echo -e "${GREEN}=== Installation Complete! ===${NC}"
    echo
    echo -e "${BLUE}Domain:${NC} $DOMAIN"
    echo -e "${BLUE}App URL:${NC} $APP_URL"
    echo -e "${BLUE}Install Directory:${NC} /var/www/$INSTALL_DIR"
    echo -e "${BLUE}Admin Panel:${NC} $APP_URL/allseeingdavid"
    echo
    echo -e "${YELLOW}Important Notes:${NC}"
    echo "1. Access your CasinoDog installation at: $APP_URL"
    echo "2. Admin panel is available at: $APP_URL/allseeingdavid"
    echo "3. If using self-signed certificates, browsers will show security warnings"
    echo "4. Replace self-signed certificates with valid SSL certificates for production"
    echo "5. Review and update /var/www/$INSTALL_DIR/.env for your specific needs"
    echo
    echo -e "${YELLOW}Service Management:${NC}"
    echo "• Restart Nginx: systemctl restart nginx"
    echo "• Restart PHP-FPM: systemctl restart php$PHP_VERSION-fpm"
    echo "• View logs: tail -f /var/www/$INSTALL_DIR/storage/logs/laravel.log"
    echo "• Queue workers: supervisorctl status casinodog-worker:*"
    echo
    print_success "Wainwright CasinoDog installation completed successfully!"
}

# Main installation flow
main() {
    print_status "Starting Wainwright CasinoDog Unified Installer..."
    
    check_root
    detect_os
    get_user_input
    
    update_system
    install_system_dependencies
    install_nginx
    install_php
    install_composer
    install_redis
    install_postgresql
    install_nodejs
    
    setup_application
    install_dependencies
    setup_database
    setup_supervisor
    set_permissions
    check_ssl_certificates
    start_services
    post_installation
    
    display_final_info
}

# Handle script interruption
trap 'print_error "Installation interrupted"; exit 1' INT TERM

# Run main function
main "$@"
