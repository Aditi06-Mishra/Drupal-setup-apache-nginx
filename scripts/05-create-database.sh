#!/bin/bash

set -e

echo "=========================================="
echo " Installing and Configuring MariaDB"
echo "=========================================="

# Get project directory
 SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
 PROJECT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
#
# # Load configuration
source "$PROJECT_DIR/config/variables.sh"
## Generate a random database password if none was provided
if [ -z "$DB_PASSWORD" ]; then
	    DB_PASSWORD="$(openssl rand -hex 24)"
fi

#save database credentials securely for later deployment steps
DB_ENV_FILE="/root/.drupal-db.env"

cat > "$DB_ENV_FILE" <<EOF
DB_NAME="$DB_NAME"
DB_USER="$DB_USER"
DB_PASSWORD="$DB_PASSWORD"
EOF

chmod 600 "$DB_ENV_FILE"
echo "Database password generated."
# echo
echo "Database name: $DB_NAME"
echo "Database user: $DB_USER"
#
# # ------------------------------------------
# # Install MariaDB
# # ------------------------------------------
#
 if command -v mariadb >/dev/null 2>&1; then
     echo "MariaDB is already installed."
     else
         echo "Installing MariaDB..."
         apt-get update
         apt-get install -y mariadb-server
            
             fi
#
#             # ------------------------------------------
#             # Start MariaDB
#             # ------------------------------------------
#
#             echo
#             echo "Starting MariaDB..."
#
             systemctl enable --now mariadb
#
             # ------------------------------------------
             # Create database
#             # ------------------------------------------
#
             echo
             echo "Creating Drupal database..."
#
             mariadb <<EOF
             CREATE DATABASE IF NOT EXISTS \`${DB_NAME}\`
             CHARACTER SET utf8mb4
             COLLATE utf8mb4_general_ci;
EOF

#             # ------------------------------------------
#             # Create database user
#             # ------------------------------------------
#
             echo
             echo "Creating Drupal database user..."
#
             mariadb <<EOF
             CREATE USER IF NOT EXISTS '${DB_USER}'@'localhost'
             IDENTIFIED BY '${DB_PASSWORD}';
EOF
#
#             # ------------------------------------------
#             # Grant privileges
#             # ------------------------------------------
#
             echo
             echo "Granting database privileges..."

             mariadb <<EOF
             GRANT ALL PRIVILEGES ON \`${DB_NAME}\`.* 
             TO '${DB_USER}'@'localhost';
             FLUSH PRIVILEGES;
EOF

             echo
             echo "=========================================="
             echo " Database setup completed"
             echo "=========================================="

             echo
             echo "Database:"
             echo "$DB_NAME"

             echo
             echo "Database user:"
             echo "$DB_USER"
