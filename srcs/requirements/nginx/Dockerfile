FROM debian:bookworm

RUN apt-get update && apt-get install -y \
    nginx openssl 

RUN mkdir -p /etc/nginx/ssl && \
    openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
    -out /etc/nginx/ssl/inception.crt \
    -keyout /etc/nginx/ssl/inception.key \
    -subj "/C=MA/ST=Beni Mellal-Khenifra/L=Khouribga/O=1337/OU=42/CN=ilel-hla.42.fr/UID=ilel-hla"

COPY conf/nginx.conf /etc/nginx/conf.d/default.conf

EXPOSE 443

CMD ["nginx", "-g", "daemon off;"]