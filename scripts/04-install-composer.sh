
set -e

echo "=========================================="
echo " Installing Composer"
echo "=========================================="

# Check whether Composer is already installed
if command -v composer >/dev/null 2>&1; then

     echo "Composer is already installed."
#
     else

         echo "Installing Composer..."

             # Install required tools
                 apt-get update
                     apt-get install -y curl unzip

                         # Download Composer installer
                             php -r "copy('https://getcomposer.org/installer', 'composer-setup.php');"

                                 # Install Composer globally
                                     php composer-setup.php \
                                             --install-dir=/usr/local/bin \
                                                     --filename=composer

                                                         # Remove installer
                                                             rm -f composer-setup.php

                                                             fi

                                                             echo
                                                             echo "Composer installation completed."

                                                             echo
                                                             echo "Composer version:"
                                                             composer --version
