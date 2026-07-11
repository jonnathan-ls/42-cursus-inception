#!/bin/bash

# Substitui ${DOMAIN_NAME} no nginx.conf pela variável de ambiente real
envsubst '$DOMAIN_NAME' < /etc/nginx/nginx.conf > /tmp/nginx.conf
mv /tmp/nginx.conf /etc/nginx/nginx.conf

# Inicia o NGINX em foreground (PID 1)
exec nginx -g "daemon off;"
