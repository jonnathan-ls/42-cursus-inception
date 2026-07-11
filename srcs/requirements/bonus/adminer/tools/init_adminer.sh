#!/bin/bash

# Cria diretório para o PID do php-fpm
mkdir -p /run/php

# Inicia o php-fpm em background
php-fpm7.4 &

# Inicia o nginx em foreground (PID 1)
exec nginx -g "daemon off;"
