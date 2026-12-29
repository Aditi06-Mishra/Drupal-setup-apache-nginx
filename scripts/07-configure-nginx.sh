set -e

echo "=========================================="
echo " Configuring Nginx for Drupal"
echo "=========================================="

# Get project directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

# # Load configuration
source "$PROJECT_DIR/config/variables.sh"
#
 NGINX_CONF_DIR="/etc/nginx/conf.d"
 NGINX_CONF_FILE="$NGINX_CONF_DIR/drupal.conf"
#
 echo
 echo "Drupal document root:"
 echo "$DRUPAL_DIR/web"
#
 echo
 echo "Nginx port:"
 echo "$NGINX_PORT"
#
# # ------------------------------------------
# # Verify Drupal exists
# # ------------------------------------------
#
 if [ ! -d "$DRUPAL_DIR/web" ]; then
     echo "ERROR: Drupal web directory does not exist:"
         echo "$DRUPAL_DIR/web"
             exit 1
 fi
#
#             # ------------------------------------------
#             # Create Nginx configuration directory
#             # ------------------------------------------
#
 mkdir -p "$NGINX_CONF_DIR"
#
#             # ------------------------------------------
#             # Install Drupal configuration
#             # ------------------------------------------
#
            echo
            echo "Installing Nginx configuration..."
#
rm -f /etc/nginx/sites-enabled/default
            cp "$PROJECT_DIR/config/nginx/drupal.conf" "$NGINX_CONF_FILE"
#
#             # ------------------------------------------
#             # Test Nginx configuration
#             # ------------------------------------------
#
             echo
             echo "Testing Nginx configuration..."
#
             nginx -t
#
#             # ------------------------------------------
#             # Enable and restart Nginx
#             # ------------------------------------------
#
             echo
             echo "Enabling Nginx..."
#
             systemctl enable nginx
#
             echo
             echo "Restarting Nginx..."
#
             systemctl restart nginx
#
             echo
             echo "=========================================="
             echo " Nginx configuration completed"
             echo "=========================================="

             echo
             echo "Nginx listening port:"
             echo "$NGINX_PORT"
