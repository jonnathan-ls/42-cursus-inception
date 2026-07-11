FROM debian:bullseye

RUN apt-get update && apt-get install -y \
    nginx \
    php7.4-fpm \
    php7.4-mysql \
    curl \
    && rm -rf /var/lib/apt/lists/*

# Baixa o Adminer (único arquivo PHP)
RUN mkdir -p /var/www/adminer \
    && curl -L https://github.com/vrana/adminer/releases/download/v4.8.1/adminer-4.8.1.php -o /var/www/adminer/index.php \
    && chown -R www-data:www-data /var/www/adminer

COPY conf/nginx.conf /etc/nginx/nginx.conf
COPY tools/init_adminer.sh /usr/local/bin/
RUN chmod +x /usr/local/bin/init_adminer.sh

EXPOSE 8080

ENTRYPOINT ["/usr/local/bin/init_adminer.sh"]
