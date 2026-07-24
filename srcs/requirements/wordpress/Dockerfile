
FROM debian:bookworm

# 1. Install PHP-FPM, MySQL extension, MariaDB client, and curl
RUN apt-get update && apt-get install -y \
    php-fpm \
    php-mysqli \
    mariadb-client \
    curl \

# 2. Configure PHP-FPM to listen on 0.0.0.0:9000 instead of local socket
RUN sed -i 's|^listen\s*=\s*.*|listen = 0.0.0.0:9000|' /etc/php/*/fpm/pool.d/www.conf

# 3. Install WP-CLI globally
RUN curl -O https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar \
    && chmod +x wp-cli.phar \
    && mv wp-cli.phar /usr/local/bin/wp

# 4. Set workdir and create required directory for PHP-FPM runtime socket/pid
WORKDIR /var/www/html
RUN mkdir -p /run/php

# 5. Copy setup script
COPY tools/setup.sh /usr/local/bin/setup.sh
RUN chmod +x /usr/local/bin/setup.sh

# 6. Expose PHP-FPM port
EXPOSE 9000

# 7. Entrypoint
ENTRYPOINT ["/usr/local/bin/setup.sh"]