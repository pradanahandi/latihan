#!/bin/bash
# Set permission setelah file di-copy
if id "www-data" &>/dev/null; then
  chown -R www-data:www-data /var/www/html/
else
  chown -R nginx:nginx /var/www/html/
fi
chmod -R 644 /var/www/html/
find /var/www/html/ -type d -exec chmod 755 {} \;
