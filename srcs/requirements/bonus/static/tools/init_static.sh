#!/bin/bash

export STATIC_INTERNAL_PORT="${STATIC_INTERNAL_PORT:-8081}"

envsubst '$STATIC_INTERNAL_PORT' < /etc/nginx/nginx.conf > /tmp/nginx.conf
mv /tmp/nginx.conf /etc/nginx/nginx.conf

exec nginx -g "daemon off;"
