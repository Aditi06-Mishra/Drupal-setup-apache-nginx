#!/bin/bash

set -e

echo "=========================================="
echo " Installing Nginx"
echo "=========================================="

# Check whether Nginx is already installed
# Check whether Nginx is already installed
 if command -v nginx >/dev/null 2>&1; then
     echo "Nginx is already installed."
     else
         echo "Installing Nginx..."
             apt-get update
                 apt-get install -y nginx
                 fi
#
                 # Enable Nginx to start automatically
                 systemctl enable nginx

                 echo
                 echo "Nginx installation completed."
                 echo "Installed version:"
		 nginx -v
