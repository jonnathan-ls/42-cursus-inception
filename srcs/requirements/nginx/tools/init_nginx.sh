#!/bin/bash

export NGINX_INTERNAL_PORT="${NGINX_INTERNAL_PORT:-443}"

envsubst '$DOMAIN_NAME $NGINX_INTERNAL_PORT' < /etc/nginx/nginx.conf > /tmp/nginx.conf
mv /tmp/nginx.conf /etc/nginx/nginx.conf

echo "✅ NGINX Setup Complete"
echo "Configured NGINX to listen on port ${NGINX_INTERNAL_PORT}"
echo "Starting NGINX..."
# Inicia o NGINX em foreground (PID 1)
exec nginx -g "daemon off;"
