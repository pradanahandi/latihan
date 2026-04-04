#!/bin/bash
set -e

# Hapus file yang tidak perlu dari web root
rm -f /var/www/html/setup.sh
rm -f /var/www/html/setup-summary.txt
rm -f /var/www/html/appspec.yml
rm -f /var/www/html/token
rm -rf /var/www/html/scripts
rm -rf /var/www/html/.github
rm -rf /var/www/html/.git
rm -rf /var/www/html/docs
rm -rf /var/www/html/openclaude

# Set permission
if id "www-data" &>/dev/null; then
  chown -R www-data:www-data /var/www/html/
else
  chown -R nginx:nginx /var/www/html/
fi

find /var/www/html/ -type f -exec chmod 644 {} \;
find /var/www/html/ -type d -exec chmod 755 {} \;
