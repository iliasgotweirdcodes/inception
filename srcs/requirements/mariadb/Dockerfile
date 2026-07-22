
FROM debian:bookworm

RUN apt-get update && apt-get install -y --no-install-recommends \
    mariadb-server mariadb-client \
    && rm -rf /var/lib/apt/lists/*

RUN mkdir -p /var/run/mysqld && chown -R mysql:mysql /var/run/mysqld

RUN sed -i 's|bind-address\s*=\s*.*|bind-address = 0.0.0.0|' /etc/mysql/mariadb.conf.d/50-server.cnf

COPY tools/setup.sh /bin/setup.sh

RUN chmod +x /bin/setup.sh

EXPOSE 3306

ENTRYPOINT ["/bin/setup.sh"]