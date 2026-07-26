#!/bin/bash

export NGINX_INTERNAL_PORT="${NGINX_INTERNAL_PORT:-443}"
export ADMINER_INTERNAL_PORT="${ADMINER_INTERNAL_PORT:-8080}"
export STATIC_INTERNAL_PORT="${STATIC_INTERNAL_PORT:-8081}"
export DASHBOARD_INTERNAL_PORT="${DASHBOARD_INTERNAL_PORT:-5000}"

envsubst '$DOMAIN_NAME $NGINX_INTERNAL_PORT $ADMINER_INTERNAL_PORT $STATIC_INTERNAL_PORT $DASHBOARD_INTERNAL_PORT' < /etc/nginx/nginx.conf > /tmp/nginx.conf
mv /tmp/nginx.conf /etc/nginx/nginx.conf

echo "✅ NGINX Setup Complete"
echo "Configured NGINX to listen on port ${NGINX_INTERNAL_PORT}"
echo "Starting NGINX..."
# Inicia o NGINX em foreground (PID 1)
exec nginx -g "daemon off;"
