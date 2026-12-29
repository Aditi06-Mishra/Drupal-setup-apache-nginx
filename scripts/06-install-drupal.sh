#!/bin/bash
set -e

echo "=========================================="
echo " Installing Drupal"
echo "=========================================="

#Get project directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

#Load configuration
source "$PROJECT_DIR/config/variables.sh"

#Load generated database credentials
DB_ENV_FILE="/root/.drupal-db.env"

if [ ! -f "$DB_ENV_FILE" ]; then
	    echo "ERROR: Database credentials file not found:"
	        echo "$DB_ENV_FILE"
		    echo "Run the database setup step first."
		        exit 1
fi

source "$DB_ENV_FILE"

#Check Composer

 if ! command -v composer >/dev/null 2>&1; then
	     echo "ERROR: Composer is not installed."
	         echo "Run the Composer installation step first."
		     exit 1
 fi

# Check OpenSSL


 if ! command -v openssl >/dev/null 2>&1; then
	     echo "ERROR: OpenSSL is not installed."
	         exit 1
 fi

# Install Drupal with Composer


 if [ -f "$DRUPAL_DIR/composer.json" ]; then

	     echo
	         echo "Drupal is already installed."
		     echo "Skipping Drupal installation."

	     else

		         echo
			     echo "Creating Drupal parent directory..."

			         mkdir -p "$(dirname "$DRUPAL_DIR")"

				     echo
				         echo "Installing Drupal with Composer..."

					     composer create-project \
						             drupal/recommended-project \
							             "$DRUPAL_DIR" \
								             --no-interaction

 fi

 # Verify Drupal installation


  if [ -f "$DRUPAL_DIR/composer.json" ]; then

	      echo
	          echo "Drupal installation completed successfully."

	  else

		      echo
		          echo "ERROR: Drupal installation could not be verified."
			      exit 1

  fi

  echo
  echo "Drupal location:"
  echo "$DRUPAL_DIR"

 # Install Drupal site



  echo
  echo "Checking Drupal site installation..."

  if [ -f "$DRUPAL_DIR/web/sites/default/settings.php" ]; then

	      echo "Drupal site is already configured."
	          echo "Skipping site installation."

	  else

		      echo "Installing Drupal site..."

		          cd "$DRUPAL_DIR"

#			      Install Drush if it is not already installed
			          if [ ! -f "$DRUPAL_DIR/vendor/bin/drush" ]; then

					          echo
						          echo "Installing Drush..."

							          composer require drush/drush --no-interaction

								      fi
#
#								          Generate Drupal administrator password


									      DRUPAL_ADMIN_PASSWORD="$(openssl rand -hex 24)"
#
#									           Save Drupal administrator credentials securely
cat > /root/.drupal-admin.env <<EOF
DRUPAL_ADMIN_USER="admin"
DRUPAL_ADMIN_PASSWORD="$DRUPAL_ADMIN_PASSWORD"
EOF
										      
										      

										           chmod 600 /root/.drupal-admin.env

											        Install Drupal site


												    vendor/bin/drush site:install standard \
													            --db-url="mysql://${DB_USER}:${DB_PASSWORD}@localhost/${DB_NAME}" \
														            --site-name="Drupal" \
															            --account-name="admin" \
																            --account-pass="$DRUPAL_ADMIN_PASSWORD" \
																	            --account-mail="admin@example.com" \
																		            --site-mail="admin@example.com" \
																			            --yes

  fi

  echo
  echo "=========================================="
  echo " Drupal installation completed"
  echo "=========================================="

  echo
  echo "Drupal location:"
  echo "$DRUPAL_DIR"

  echo
  echo "Admin credentials:"
  echo "/root/.drupal-admin.env"
