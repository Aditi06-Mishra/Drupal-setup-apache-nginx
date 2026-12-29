#!/bin/bash

set -e

echo "=========================================="
echo " Configuring Apache for Drupal"
echo "=========================================="
# Get project directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

 # Load configuration
source "$PROJECT_DIR/config/variables.sh"

APACHE_CONF_DIR="/etc/apache2/sites-available"
APACHE_CONF_FILE="$APACHE_CONF_DIR/drupal.conf"

echo
echo "Drupal document root:"
echo "$DRUPAL_DIR/web"

echo
echo "Apache port:"
echo "$APACHE_PORT"
# Verify Drupal exists
if [ ! -d "$DRUPAL_DIR/web" ]; then
   echo "ERROR: Drupal web directory does not exist:"
   echo "$DRUPAL_DIR/web"
   exit 1
fi
# Configure Apache port
echo
echo "Configuring Apache to listen on port $APACHE_PORT..."
#
if grep -q "^Listen $APACHE_PORT" /etc/apache2/ports.conf; then
     echo "Apache is already configured for port $APACHE_PORT."
else
     echo "Listen $APACHE_PORT" >> /etc/apache2/ports.conf
fi

# Enable required Apache modules
echo
echo "Enabling required Apache modules..."

a2enmod rewrite
a2enmod proxy
a2enmod proxy_fcgi



# Install VirtualHost configuration
echo
echo "Installing Apache Drupal configuration..."

mkdir -p "$APACHE_CONF_DIR"

cp "$PROJECT_DIR/config/apache/drupal.conf" "$APACHE_CONF_FILE"



# Enable Drupal site
echo
echo "Enabling Drupal Apache site..."

a2ensite drupal.conf


# Test Apache configuration
echo
echo "Testing Apache configuration..."

apache2ctl configtest


# Enable and restart Apache
echo
echo "Enabling Apache..."

systemctl enable apache2

echo
echo "Restarting Apache..."

systemctl restart apache2

echo
echo "=========================================="
echo " Apache configuration completed"
echo "=========================================="

echo
echo "Apache listening port:"
echo "$APACHE_PORT"
