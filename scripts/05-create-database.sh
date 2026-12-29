#!/bin/bash
set -e

echo "=========================================="
echo " Installing and Configuring MariaDB"
echo "=========================================="

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

source "$PROJECT_DIR/config/variables.sh"

DB_ENV_FILE="/root/.drupal-db.env"

# Reuse existing database credentials on deployment reruns.
if [ -f "$DB_ENV_FILE" ]; then
    source "$DB_ENV_FILE"
    echo "Existing database credentials found. Reusing them."
else
    if [ -z "$DB_PASSWORD" ]; then
        DB_PASSWORD="$(openssl rand -hex 24)"
    fi

    cat > "$DB_ENV_FILE" <<DBEOF
DB_NAME="$DB_NAME"
DB_USER="$DB_USER"
DB_PASSWORD="$DB_PASSWORD"
DBEOF

    chmod 600 "$DB_ENV_FILE"
    echo "Database credentials created."
fi

echo "Database name: $DB_NAME"
echo "Database user: $DB_USER"

if command -v mariadb >/dev/null 2>&1; then
    echo "MariaDB is already installed."
else
    echo "Installing MariaDB..."
    apt-get update
    apt-get install -y mariadb-server
fi

echo
echo "Starting MariaDB..."
systemctl enable --now mariadb

echo
echo "Creating Drupal database..."

mariadb <<DBEOF
CREATE DATABASE IF NOT EXISTS \`${DB_NAME}\`
CHARACTER SET utf8mb4
COLLATE utf8mb4_general_ci;
DBEOF

echo
echo "Creating Drupal database user..."

mariadb <<DBEOF
CREATE USER IF NOT EXISTS '${DB_USER}'@'localhost'
IDENTIFIED BY '${DB_PASSWORD}';
DBEOF

echo
echo "Granting database privileges..."

mariadb <<DBEOF
GRANT ALL PRIVILEGES ON \`${DB_NAME}\`.*
TO '${DB_USER}'@'localhost';
FLUSH PRIVILEGES;
DBEOF

echo
echo "=========================================="
echo " Database setup completed"
echo "=========================================="
