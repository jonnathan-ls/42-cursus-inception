#!/bin/bash

set -e

# Cria diretório para o socket e corrige permissões
mkdir -p /run/mysqld
chown -R mysql:mysql /run/mysqld /var/lib/mysql

# Se o datadir está vazio, inicializa as tabelas de sistema
if [ ! -d /var/lib/mysql/mysql ]; then
    mariadb-install-db --user=mysql --datadir=/var/lib/mysql >/dev/null
fi

db_password="$(cat /run/secrets/db_password)"
db_root_password="$(cat /run/secrets/db_root_password)"

# Executa a configuração inicial em modo bootstrap, sem deixar daemon em background
cat <<EOF | mariadbd --bootstrap --user=mysql --datadir=/var/lib/mysql >/dev/null
USE mysql;
FLUSH PRIVILEGES;
CREATE DATABASE IF NOT EXISTS ${MYSQL_DATABASE};
CREATE USER IF NOT EXISTS '${MYSQL_USER}'@'%' IDENTIFIED BY '${db_password}';
GRANT ALL PRIVILEGES ON ${MYSQL_DATABASE}.* TO '${MYSQL_USER}'@'%';
ALTER USER 'root'@'localhost' IDENTIFIED BY '${db_root_password}';
FLUSH PRIVILEGES;
EOF

echo "✅ MariaDB Setup Complete"
echo "Configured MariaDB to listen on port ${MARIADB_INTERNAL_PORT:-3306}"
echo "Database: ${MYSQL_DATABASE}"
echo "User: ${MYSQL_USER}" 
echo "Starting MariaDB server..."
# Inicia o mariadbd em foreground (PID 1)
exec mariadbd --bind-address=0.0.0.0 --port=${MARIADB_INTERNAL_PORT} --user=mysql --datadir=/var/lib/mysql