

#!/bin/bash
set -e

echo "=========================================="
echo " Setting Drupal Permissions"
echo "=========================================="

# Get project directory
 SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
 PROJECT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
#
# # Load configuration
source "$PROJECT_DIR/config/variables.sh"


echo
echo "Drupal directory:"
echo "$DRUPAL_DIR"


# Verify Drupal exists
if [ ! -d "$DRUPAL_DIR" ]; then
	    echo "ERROR: Drupal directory does not exist:"
	        echo "$DRUPAL_DIR"
		    exit 1
fi






# Detect web server user
if id apache >/dev/null 2>&1; then
	    WEB_USER="apache"
	        WEB_GROUP="apache"
	elif id www-data >/dev/null 2>&1; then
		    WEB_USER="www-data"
		        WEB_GROUP="www-data"
		else
			    echo "ERROR: Could not detect Apache/www-data user."
			        exit 1
fi

echo
echo "Web server user:"
echo "$WEB_USER"





# Set ownership
#
echo
echo "Setting Drupal ownership..."

chown -R "$WEB_USER:$WEB_GROUP" "$DRUPAL_DIR"

# Set base permissions
 echo
 echo "Setting base permissions..."
 find "$DRUPAL_DIR" -type d -exec chmod 755 {} \;
 find "$DRUPAL_DIR" -type f -exec chmod 644 {} \;


# Drupal files directory
 FILES_DIR="$DRUPAL_DIR/web/sites/default/files"

 echo
 echo "Configuring Drupal files directory..."

 mkdir -p "$FILES_DIR"

 chown -R "$WEB_USER:$WEB_GROUP" "$FILES_DIR"

 chmod -R 775 "$FILES_DIR"



 # Settings directory
 SETTINGS_DIR="$DRUPAL_DIR/web/sites/default"

 if [ -f "$SETTINGS_DIR/settings.php" ]; then
	     chmod 644 "$SETTINGS_DIR/settings.php"
 fi

 if [ -f "$SETTINGS_DIR/services.yml" ]; then
	     chmod 644 "$SETTINGS_DIR/services.yml"
 fi

 echo
 echo "=========================================="
 echo " Drupal permissions configured"
 echo "=========================================="

