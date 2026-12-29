#!/bin/bash 
set -e

echo "=========================================="
echo " Testing Drupal Deployment"
echo "=========================================="

# Get project directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

# Load configuration
source "$PROJECT_DIR/config/variables.sh"

echo
echo "Checking required services..."

# Test Nginx
echo
echo "[1] Checking Nginx..."

if systemctl is-active --quiet nginx; then
	    echo "Nginx: RUNNING"
    else
	        echo "ERROR: Nginx is not running."
		    exit 1
fi

# Test Apache
echo
echo "[2] Checking Apache..."

if systemctl is-active --quiet apache2; then
	    echo "Apache: RUNNING"
    else
	        echo "ERROR: Apache is not running."
		    exit 1
fi

# Test PHP-FPM
echo
echo "[3] Checking PHP-FPM..."

if systemctl is-active --quiet php8.3-fpm; then
	    echo "PHP-FPM: RUNNING"
    else
	        echo "ERROR: PHP-FPM is not running."
		    exit 1
fi

# Test MariaDB
echo
echo "[4] Checking MariaDB..."

if systemctl is-active --quiet mariadb; then
	    echo "MariaDB: RUNNING"
    else
	        echo "ERROR: MariaDB is not running."
		    exit 1
fi

# Test Drupal directory
echo
echo "[5] Checking Drupal..."

if [ -d "$DRUPAL_DIR/web" ]; then
	    echo "Drupal directory: FOUND"
    else
	        echo "ERROR: Drupal web directory not found."
		    exit 1
fi

# Test Nginx port
echo
echo "[6] Checking Nginx port $NGINX_PORT..."

if ss -lnt | grep -q ":$NGINX_PORT "; then
	    echo "Nginx port $NGINX_PORT: LISTENING"
    else
	        echo "ERROR: Nginx port $NGINX_PORT is not listening."
		    exit 1
fi

# Test Apache port
echo
echo "[7] Checking Apache port $APACHE_PORT..."

if ss -lnt | grep -q ":$APACHE_PORT "; then
	    echo "Apache port $APACHE_PORT: LISTENING"
    else
	        echo "ERROR: Apache port $APACHE_PORT is not listening."
		    exit 1
fi

# Final result
echo
echo "=========================================="
echo " Deployment test completed successfully"
echo "=========================================="

echo
echo "Nginx : http://<EC2-PUBLIC-IP>:$NGINX_PORT"
echo "Apache: http://<EC2-PUBLIC-IP>:$APACHE_PORT"
