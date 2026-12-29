#!/bin/bash

# ==========================================
# # Drupal Deployment Configuration
# # ==========================================
#
# # Application
 export PROJECT_NAME="Drupal"
 export DRUPAL_DIR="/var/www/drupal"

# # Web server ports
 export NGINX_PORT="8084"
 export APACHE_PORT="8085"
#
# # PHP
 export PHP_VERSION="8.3"
#
# # Databases
export DB_NAME="drupal"
export DB_USER="drupal_user"
#
# # Temporary database password
export DB_PASSWORD=""
