#!/bin/bash

set -e

echo "=========================================="
echo " Installing PHP and PHP-FPM"
echo "=========================================="

# Load central configuration
# SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# PROJECT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
#
# source "$PROJECT_DIR/config/variables.sh"
#
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

source "$PROJECT_DIR/config/variables.sh"


 echo "Requested PHP version: $PHP_VERSION"
#
# # Check whether PHP is already installed
 if command -v php >/dev/null 2>&1; then
     echo "PHP is already installed."
     else
         echo "Installing PHP..."

             apt-get update
	     apt-get install -y \
                     php \
                             php-cli \
                                     php-fpm \
                                             php-common \
                                                     php-mysql \
                                                             php-gd \
                                                                     php-xml \
                                                                            php-mbstring \
                                                                                    php-opcache \
                                                                                             php-json \
                                                                                                     php-curl \
                                                                                                            php-zip \
                                                                                                                     php-intl \
                                                                                                                             php-bcmath
                                                                                                                             fi

                                                                                                                             echo
                                                                                                                             echo "PHP installation completed."

                                                                                                                             echo
                                                                                                                             echo "PHP version:"
                                                                                                                             php -v

                                                                                                                             echo
                                                                                                                             echo "PHP-FPM service:"
                                                                                                                             systemctl enable --now php8.3-fpm

                                                                                                                             echo
                                                                                                                             echo "PHP modules:"
                                                                                                                             php -i
