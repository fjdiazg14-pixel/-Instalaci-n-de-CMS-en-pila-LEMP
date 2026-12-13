#!/bin/bash
export DEBIAN_FRONTEND=noninteractive
source /vagrant/.env
curl -O https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar
chmod +x wp-cli.phar
mv wp-cli.phar /usr/local/bin/wp
rm -rf /var/www/html/*
mkdir -p /var/www/html/wordpress
cd /var/www/html/wordpress
wp core download --allow-root
wp config create --dbname="$DB_NAME" --dbuser="$DB_USER" --dbpass="$DB_PASS" --dbhost="localhost" --allow-root
wp core install --url="https://localhost:8443" --title="$WP_TITLE" --admin_user="$WP_ADMIN_USER" --admin_password="$WP_ADMIN_PASS" --admin_email="$WP_ADMIN_EMAIL" --skip-email --allow-root
wp language core install es_ES --allow-root
wp site switch-language es_ES --allow-root
wp option update timezone_string "Europe/Madrid" --allow-root
wp rewrite structure '/%postname%/' --hard --allow-root
wp theme install astra --activate --allow-root
wp plugin install wordpress-seo classic-editor --activate --allow-root
wp user create "$WP_EDITOR_USER" "$WP_EDITOR_EMAIL" --role=editor --user_pass="$WP_EDITOR_PASS" --allow-root
wp user create "$WP_AUTHOR_USER" "$WP_AUTHOR_EMAIL" --role=author --user_pass="$WP_AUTHOR_PASS" --allow-root
wp user create "$WP_CONTRIBUTOR_USER" "$WP_CONTRIBUTOR_EMAIL" --role=contributor --user_pass="$WP_CONTRIBUTOR_PASS" --allow-root
wp post create --post_type=page --post_title="Página principal" --post_content="Página de Francisco Javier." --post_status=publish --allow-root
wp post create --post_type=post --post_title="Primera entrada" --post_content="Contenido de la primera entrada." --post_status=publish --allow-root
wp post create --post_type=post --post_title="Segunda entrada" --post_content="Contenido de la segunda entrada." --post_status=publish --allow-root
chown -R www-data:www-data /var/www/html/wordpress
chmod -R 644 /var/www/html/wordpress
chmod -R +X /var/www/html/wordpress
chmod 640 /var/www/html/wordpress/wp-config.php
