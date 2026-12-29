#!/bin/bash

set -e

echo "=========================================="
echo " Installing Apache"
echo "=========================================="

if command -v apache2 >/dev/null 2>&1; then
    echo "Apache is already installed."
else
    echo "Installing Apache..."
    apt-get update
    apt-get install -y apache2
fi

systemctl enable apache2

echo
echo "Apache installation completed."

echo "Installed version:"
apache2 -v
