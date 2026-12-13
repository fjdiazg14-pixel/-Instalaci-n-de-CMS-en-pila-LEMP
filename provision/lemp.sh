#!/bin/bash
export DEBIAN_FRONTEND=noninteractive

if [ -f /vagrant/.env ]; then
    set -a
    source /vagrant/.env
    set +a
else
    echo "ERROR: No se encuentra el fichero /vagrant/.env"
    exit 1
fi

apt-get update -y
apt-get install -y nginx mariadb-server curl unzip php-fpm php-mysql php-curl php-gd php-mbstring php-xml php-xmlrpc php-soap php-intl php-zip

sed -i 's/^bind-address.*/bind-address = 127.0.0.1/' /etc/mysql/mariadb.conf.d/50-server.cnf
systemctl restart mariadb
systemctl enable mariadb

mysql -e "CREATE DATABASE IF NOT EXISTS ${DB_NAME} DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"
mysql -e "CREATE USER IF NOT EXISTS '${DB_USER}'@'localhost' IDENTIFIED BY '${DB_PASS}';"
mysql -e "GRANT ALL PRIVILEGES ON ${DB_NAME}.* TO '${DB_USER}'@'localhost';"
mysql -e "FLUSH PRIVILEGES;"

sed -i 's/upload_max_filesize = 2M/upload_max_filesize = 64M/g' /etc/php/8.2/fpm/php.ini
sed -i 's/post_max_size = 8M/post_max_size = 64M/g' /etc/php/8.2/fpm/php.ini
systemctl restart php8.2-fpm

rm -f /etc/nginx/sites-enabled/default

cat << EOF > /etc/nginx/sites-available/wordpress
server {
    listen 80;
    server_name localhost;
    root /var/www/html/wordpress;
    index index.php index.html index.htm;

    client_max_body_size 64M;

    location / {
        try_files \$uri \$uri/ /index.php?\$args;
    }

    location ~ \.php\$ {
        include snippets/fastcgi-php.conf;
        fastcgi_pass unix:/run/php/php8.2-fpm.sock;
    }

    location ~ /\.ht {
        deny all;
    }
}
EOF

ln -sf /etc/nginx/sites-available/wordpress /etc/nginx/sites-enabled/
nginx -t && systemctl restart nginx
systemctl enable nginx
