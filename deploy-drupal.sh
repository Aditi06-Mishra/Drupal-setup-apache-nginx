#!/bin/bash

set -e

# ==========================================
# # Drupal Apache + Nginx Deployment
# # ==========================================
#
 PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
#
 echo "=========================================="
 echo " Drupal Apache + Nginx Deployment"
 echo "=========================================="
#
# # ------------------------------------------
# # Step 1: Check root privileges
# # ------------------------------------------
#
 echo
 echo "[1/11] Checking root privileges..."
#
 if [ "$EUID" -ne 0 ]; then
     echo "ERROR: This deployment must be run with sudo."
         echo
             echo "Run:"
                 echo "sudo bash deploy-drupal.sh"
                     exit 1
                     fi

                     echo "Root privileges confirmed."
#
#                     # ------------------------------------------
#                     # Step 2: Set script permissions
#                     # ------------------------------------------
#
                     echo
                     echo "[2/11] Setting script permissions..."

                     chmod +x "$PROJECT_DIR"/scripts/*.sh
                     chmod +x "$PROJECT_DIR"/cloud-shell/*.sh 2>/dev/null || true
#
                     echo "Script permissions configured."
#
#                     # ------------------------------------------
#                     # Step 3: Load configuration
#                     # ------------------------------------------
#
                     echo
                     echo "[3/11] Loading configuration..."
#
                     source "$PROJECT_DIR/config/variables.sh"
#
                     echo "Configuration loaded."
#
#                     # ------------------------------------------
#                     # Step 4: Install Nginx
#                     # ------------------------------------------
#
                     echo
                     echo "[4/11] Installing Nginx..."
#
                     bash "$PROJECT_DIR/scripts/01-install-nginx.sh"
#
#                     # ------------------------------------------
#                     # Step 5: Install Apache
#                     # ------------------------------------------
#
                     echo
                     echo "[5/11] Installing Apache..."
#
                     bash "$PROJECT_DIR/scripts/02-install-apache.sh"
#
#                     # ------------------------------------------
#                     # Step 6: Install PHP
#                     # ------------------------------------------
#
                     echo
                     echo "[6/11] Installing PHP..."
#
                     bash "$PROJECT_DIR/scripts/03-install-php.sh"
#
#                     # ------------------------------------------
#                     # Step 7: Install Composer
#                     # ------------------------------------------

                     echo
                     echo "[7/11] Installing Composer..."
#
                     bash "$PROJECT_DIR/scripts/04-install-composer.sh"
#
#                     # ------------------------------------------
#                     # Step 8: Create database
#                     # ------------------------------------------
#
                     echo
                     echo "[8/11] Creating database..."
#
                     bash "$PROJECT_DIR/scripts/05-create-database.sh"
#
#                     # ------------------------------------------
#                     # Step 9: Install Drupal
#                     # ------------------------------------------

                     echo
                     echo "[9/11] Installing Drupal..."
#
                     bash "$PROJECT_DIR/scripts/06-install-drupal.sh"
#
#                     # ------------------------------------------
#                     # Step 10: Configure web servers
#                     # ------------------------------------------
#
                     echo
                     echo "[10/11] Configuring web servers..."
#
                     bash "$PROJECT_DIR/scripts/07-configure-nginx.sh"
                     bash "$PROJECT_DIR/scripts/08-configure-apache.sh"
#
#                     # ------------------------------------------
#                     # Step 11: Permissions and testing
#                     # ------------------------------------------
#
                     echo
                     echo "[11/11] Setting permissions and testing..."
#
                     bash "$PROJECT_DIR/scripts/09-set-permissions.sh"
                     bash "$PROJECT_DIR/scripts/10-test-deployment.sh"
#
#                     # ------------------------------------------
#                     # Deployment complete
#                     # ------------------------------------------

                     echo
                     echo "=========================================="
                     echo " Drupal deployment completed successfully"
                     echo "=========================================="

                     echo
                     echo "Nginx:  http://<EC2-PUBLIC-IP>:${NGINX_PORT}"
                     echo "Apache: http://<EC2-PUBLIC-IP>:${APACHE_PORT}"
                     echo
