#!/bin/bash

# Start a single foreground PHP server for Adminer.
echo "✅ Adminer Setup Complete"
echo "Configured Adminer to listen on port ${ADMINER_INTERNAL_PORT:-8080}"
echo "Starting Adminer..."
exec php -S "0.0.0.0:${ADMINER_INTERNAL_PORT:-8080}" -t /var/www/adminer
