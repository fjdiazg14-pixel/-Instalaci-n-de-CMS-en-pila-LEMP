#!/bin/bash
export DEBIAN_FRONTEND=noninteractive
cd /var/www/html/wordpress
wp config set DISALLOW_FILE_EDIT true --raw --allow-root
sed -i 's/server_name localhost;/server_name localhost;\n    server_tokens off;\n    location = \/xmlrpc.php { deny all; access_log off; log_not_found off; }/g' /etc/nginx/sites-available/wordpress
nginx -t
systemctl restart nginx
cat << 'EOF' >> wp-content/themes/astra/functions.php
remove_action('wp_head', 'wp_generator');
add_filter('the_generator', '__return_empty_string');
EOF
rm -f readme.html license.txt wp-config-sample.php
wp plugin install limit-login-attempts-reloaded --activate --allow-root
chown -R www-data:www-data /var/www/html/wordpress
chmod -R 644 /var/www/html/wordpress
chmod -R +X /var/www/html/wordpress
chmod 640 /var/www/html/wordpress/wp-config.php
