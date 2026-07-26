#!/bin/bash

# Espera o MariaDB ficar pronto (loop de retry)
until mysqladmin -h mariadb -u "${MYSQL_USER}" -p"$(cat /run/secrets/db_password)" ping --silent; do
    echo "Aguardando MariaDB ficar pronto..."
    sleep 2
done

# Se o WordPress não estiver instalado (wp-config.php não existe)
if [ ! -f /var/www/html/wp-config.php ]; then

    # Baixa o WordPress
    wp core download --allow-root

    # Cria o wp-config.php com as credenciais do banco
    wp config create \
        --dbname="${MYSQL_DATABASE}" \
        --dbuser="${MYSQL_USER}" \
        --dbpass="$(cat /run/secrets/db_password)" \
        --dbhost=mariadb \
        --allow-root

    # Configura Redis no wp-config.php
    wp config set WP_REDIS_HOST redis --allow-root
    wp config set WP_REDIS_PORT ${REDIS_INTERNAL_PORT} --allow-root

    # Instala e ativa o plugin Redis Object Cache
    wp plugin install redis-cache --activate --allow-root

    # Instala o WordPress (cria o banco de dados e o admin)
    wp core install \
        --url="${DOMAIN_NAME}" \
        --title="${WP_TITLE}" \
        --admin_user="${WP_ADMIN_USER}" \
        --admin_password="$(cat /run/secrets/credentials)" \
        --admin_email="${WP_ADMIN_EMAIL}" \
        --allow-root

    # Cria o segundo usuário (não-admin)
    wp user create "${WP_USER}" "${WP_USER_EMAIL}" \
        --role=editor \
        --user_pass="$(cat /run/secrets/credentials)" \
        --allow-root

    # Habilita o Redis como backend de cache (requer WordPress instalado)
    wp redis enable --allow-root
fi

# Garante que o Redis Object Cache esteja habilitado (útil em reinicios)
if ! wp redis status --allow-root 2>/dev/null | grep -q "Status: Connected"; then
    # Remove object-cache.php se existir e conexão falhou
    rm -f /var/www/html/wp-content/object-cache.php
    wp plugin install redis-cache --activate --allow-root 2>/dev/null || true
    wp redis enable --allow-root 2>/dev/null || true
fi

# Cria diretório para o PID do php-fpm
mkdir -p /run/php

echo "✅ WordPress Setup Complete"
echo "Configured WordPress with the following settings:"
echo "Database: ${MYSQL_DATABASE}"
echo "User: ${MYSQL_USER}"
echo "Starting WordPress..."

# Inicia o php-fpm em foreground (PID 1)
exec php-fpm8.2 -F