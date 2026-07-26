#!/bin/sh

echo "✅ Dashboard Setup Complete"
echo "Configured Dashboard to listen on port ${DASHBOARD_INTERNAL_PORT:-3000}"
echo "Starting Dashboard..."
node /app/server.js
