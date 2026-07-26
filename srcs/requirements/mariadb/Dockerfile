
FROM debian:bookworm

# Install MariaDB server and client
RUN apt-get update && apt-get install -y \
    mariadb-server mariadb-client

# Ensure MySQL runtime socket directory exists with proper permissions
RUN mkdir -p /var/run/mysqld && chown -R mysql:mysql /var/run/mysqld

# Allow remote connections from other containers in the network (bind 0.0.0.0)
RUN sed -i 's|bind-address\s*=\s*.*|bind-address = 0.0.0.0|' /etc/mysql/mariadb.conf.d/50-server.cnf

# Copy setup script and make executable
COPY tools/setup.sh /bin/setup.sh
RUN chmod +x /bin/setup.sh

# Expose default MariaDB port
EXPOSE 3306

# Execute entrypoint
ENTRYPOINT ["/bin/setup.sh"]