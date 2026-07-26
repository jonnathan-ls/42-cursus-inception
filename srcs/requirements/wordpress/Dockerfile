FROM debian:bookworm

RUN apt-get update && apt-get install -y \
    php8.2-fpm \
    php8.2-mysql \
    php8.2-curl \
    php8.2-gd \
    php8.2-mbstring \
    php8.2-xml \
    php8.2-zip \
    php8.2-redis \
    curl \
    mariadb-client \
    && rm -rf /var/lib/apt/lists/*

# Baixa o WP-CLI (ferramenta de linha de comando do WordPress)
RUN curl -O https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar \
    && chmod +x wp-cli.phar \
    && mv wp-cli.phar /usr/local/bin/wp

# Cria o diretório do WordPress
RUN mkdir -p /var/www/html \
    && chown -R www-data:www-data /var/www/html

COPY conf/www.conf /etc/php/8.2/fpm/pool.d/www.conf
COPY tools/init_wp.sh /usr/local/bin/

RUN chmod +x /usr/local/bin/init_wp.sh

WORKDIR /var/www/html

EXPOSE ${WORDPRESS_INTERNAL_PORT}

ENTRYPOINT ["init_wp.sh"]