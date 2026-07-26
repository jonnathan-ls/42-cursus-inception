#!/bin/sh

sed -i "s/port 6379/port ${REDIS_INTERNAL_PORT}/" /etc/redis/redis.conf
echo "✅ Redis Setup Complete"
echo "Configured Redis to listen on port ${REDIS_INTERNAL_PORT}"
echo "Starting Redis server..."
exec redis-server /etc/redis/redis.conf
