FROM debian:bookworm

RUN apt-get update && apt-get install -y \
    php-fpm php-mysqli mariadb-client curl

RUN sed -i 's|^listen\s*=\s*.*|listen = 0.0.0.0:9000|' /etc/php/*/fpm/pool.d/www.conf

RUN curl -O https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar \
    && chmod +x wp-cli.phar \
    && mv wp-cli.phar /usr/local/bin/wp

WORKDIR /var/www/html
RUN mkdir -p /run/php

COPY tools/setup.sh /usr/local/bin/setup.sh
RUN chmod +x /usr/local/bin/setup.sh


ENTRYPOINT ["/usr/local/bin/setup.sh"]