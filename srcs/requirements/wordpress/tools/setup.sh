#!/bin/bash
set -e

DB_PASSWORD=$(cat /run/secrets/db_password)

echo "Waiting for MariaDB connection..."
until mariadb-admin ping -h mariadb -u"${MYSQL_USER}" -p"${DB_PASSWORD}" --silent; do
    sleep 2
done
echo "MariaDB connected successfully!"

if [ ! -f /var/www/html/wp-config.php ]; then
    if [ ! -f /var/www/html/wp-load.php ]; then
        echo "Downloading WordPress core files..."
        wp core download --allow-root --path=/var/www/html
    fi

    WP_ADMIN_PASSWORD=$(cat /run/secrets/wp_admin_password)
    WP_USER_PASSWORD=$(cat /run/secrets/wp_user_password)

    echo "Creating wp-config.php..."
    wp config create --allow-root \
        --path=/var/www/html \
        --dbname="${MYSQL_DATABASE}" \
        --dbuser="${MYSQL_USER}" \
        --dbpass="${DB_PASSWORD}" \
        --dbhost=mariadb

    echo "Installing WordPress core..."
    wp core install --allow-root \
        --path=/var/www/html \
        --url="https://${DOMAIN_NAME}" \
        --title="${WP_TITLE}" \
        --admin_user="${WP_ADMIN_USER}" \
        --admin_password="${WP_ADMIN_PASSWORD}" \
        --admin_email="${WP_ADMIN_EMAIL}"

    echo "Creating secondary user..."
    wp user create --allow-root \
        --path=/var/www/html \
        "${WP_USER}" "${WP_USER_EMAIL}" \
        --role=author \
        --user_pass="${WP_USER_PASSWORD}"

    echo "Setting web server directory ownership..."
    chown -R www-data:www-data /var/www/html
fi

echo "WordPress is ready!"
exec php-fpm8.2 -F