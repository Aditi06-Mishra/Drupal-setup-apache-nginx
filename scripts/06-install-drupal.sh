#!/bin/bash
set -e

echo "=========================================="
echo " Installing Drupal"
echo "=========================================="

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

source "$PROJECT_DIR/config/variables.sh"

DB_ENV_FILE="/root/.drupal-db.env"

if [ ! -f "$DB_ENV_FILE" ]; then
    echo "ERROR: Database credentials file not found:"
    echo "$DB_ENV_FILE"
    echo "Run the database setup step first."
    exit 1
fi

source "$DB_ENV_FILE"

if ! command -v composer >/dev/null 2>&1; then
    echo "ERROR: Composer is not installed."
    exit 1
fi

if [ -f "$DRUPAL_DIR/composer.json" ]; then
    echo
    echo "Drupal code is already installed."
    echo "Skipping Composer installation."
else
    echo
    echo "Creating Drupal parent directory..."
    mkdir -p "$(dirname "$DRUPAL_DIR")"

    echo
    echo "Installing Drupal with Composer..."

    composer create-project \
        drupal/recommended-project:^11.0 \
        "$DRUPAL_DIR" \
        --no-interaction
fi

if [ ! -f "$DRUPAL_DIR/composer.json" ]; then
    echo "ERROR: Drupal installation could not be verified."
    exit 1
fi

echo
echo "Drupal code installation completed successfully."

if [ ! -d "$DRUPAL_DIR/web" ]; then
    echo "ERROR: Drupal web directory does not exist:"
    echo "$DRUPAL_DIR/web"
    exit 1
fi

echo
echo "Drupal location:"
echo "$DRUPAL_DIR"

echo
echo "Drupal web directory:"
echo "$DRUPAL_DIR/web"

echo
echo "=========================================="
echo " Drupal code installation completed"
echo "=========================================="

echo
echo "NOTE:"
echo "Drupal database/site installation will be completed"
echo "through the Drupal web installer."
echo
echo "Open:"
echo "Drupal login: http://<EC2-PUBLIC-IP>:${NGINX_PORT}/user/login"
