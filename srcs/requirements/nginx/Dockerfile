
FROM debian:bookworm

# Install NGINX and OpenSSL (for generating self-signed SSL certificates)
RUN apt-get update && apt-get install -y \
    nginx openssl 

# Create directory for SSL keys/certs and generate a self-signed TLS certificate
RUN mkdir -p /etc/nginx/ssl && \
    openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
    -out /etc/nginx/ssl/inception.crt \
    -keyout /etc/nginx/ssl/inception.key \
    -subj "/C=MA/ST=Beni Mellal-Khenifra/L=Khouribga/O=1337/OU=42/CN=ilel-hla.42.fr/UID=ilel-hla"

# Copy custom NGINX configuration into the container
COPY conf/nginx.conf /etc/nginx/conf.d/default.conf

# Expose HTTPS port (Port 443 ONLY)
EXPOSE 443

# Run NGINX in the foreground (PID 1 management)
CMD ["nginx", "-g", "daemon off;"]