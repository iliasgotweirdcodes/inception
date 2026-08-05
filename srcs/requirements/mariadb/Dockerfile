FROM debian:bookworm

RUN apt-get update && apt-get install -y \
    mariadb-server mariadb-client

RUN mkdir -p /var/run/mysqld && chown -R mysql:mysql /var/run/mysqld

RUN sed -i 's|bind-address\s*=\s*.*|bind-address = 0.0.0.0|' /etc/mysql/mariadb.conf.d/50-server.cnf

COPY tools/setup.sh /usr/local/bin/setup.sh
RUN chmod +x /usr/local/bin/setup.sh

ENTRYPOINT ["/usr/local/bin/setup.sh"]