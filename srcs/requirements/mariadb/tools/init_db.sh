#!/bin/bash

# Cria diretório para o socket e corrige permissões
mkdir -p /run/mysqld
chown -R mysql:mysql /run/mysqld
chown -R mysql:mysql /var/lib/mysql

# Se o datadir está vazio, inicializa as tabelas de sistema
if [ ! -d /var/lib/mysql/mysql ]; then
    mysql_install_db --user=mysql --datadir=/var/lib/mysql --rpm >/dev/null 2>&1
fi

# Inicia o mariadbd temporariamente para poder rodar comandos SQL
mariadbd --skip-networking --bind-address=0.0.0.0 &
PID=$!

# Espera o socket ficar disponível
for i in {1..30}; do
    if [ -S /run/mysqld/mysqld.sock ]; then
        break
    fi
    sleep 1
done

# Se o socket não apareceu, aborta
if [ ! -S /run/mysqld/mysqld.sock ]; then
    echo "Erro: MariaDB não iniciou a tempo"
    exit 1
fi

# Cria o banco se não existir
mysql -e "CREATE DATABASE IF NOT EXISTS ${MYSQL_DATABASE};"

# Cria o usuário e dá privilégios
mysql -e "CREATE USER IF NOT EXISTS '${MYSQL_USER}'@'%' IDENTIFIED BY '$(cat /run/secrets/db_password)';"
mysql -e "GRANT ALL PRIVILEGES ON ${MYSQL_DATABASE}.* TO '${MYSQL_USER}'@'%';"
mysql -e "FLUSH PRIVILEGES;"

# Define a senha do root
mysql -e "ALTER USER 'root'@'localhost' IDENTIFIED BY '$(cat /run/secrets/db_root_password)';"

# Para o daemon temporário
mysqladmin -u root -p"$(cat /run/secrets/db_root_password)" shutdown
wait $PID

# Inicia o mariadbd em foreground (PID 1)
exec mariadbd --bind-address=0.0.0.0