#!/bin/bash
set -e

service mariadb start

DB_PASSWORD=$(cat /run/secrets/db_password)
DB_PASS_ROOT=$(cat /run/secrets/db_root_password)

mariadb -v -u root << EOF
CREATE DATABASE IF NOT EXISTS $MYSQL_DATABASE;
CREATE USER IF NOT EXISTS '$MYSQL_USER'@'%' IDENTIFIED BY '$DB_PASSWORD';
GRANT ALL PRIVILEGES ON $MYSQL_DATABASE.* TO '$MYSQL_USER'@'%';
ALTER USER 'root'@'localhost' IDENTIFIED BY '$DB_PASS_ROOT';
FLUSH PRIVILEGES;
EOF

service mariadb stop

echo "MariaDB is ready!"
exec mariadbd --user=mysql