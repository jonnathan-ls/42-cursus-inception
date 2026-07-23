FROM debian:bookworm

RUN apt-get update && apt-get install -y \
    php8.2-cli \
    php8.2-mysql \
    curl \
    && rm -rf /var/lib/apt/lists/*

# Baixa o Adminer (único arquivo PHP)
RUN mkdir -p /var/www/adminer \
    && curl -L https://github.com/vrana/adminer/releases/download/v4.8.1/adminer-4.8.1.php -o /var/www/adminer/index.php \
    && chown -R www-data:www-data /var/www/adminer

COPY tools/init_adminer.sh /usr/local/bin/
RUN chmod +x /usr/local/bin/init_adminer.sh

EXPOSE 8080

ENTRYPOINT ["/usr/local/bin/init_adminer.sh"]
