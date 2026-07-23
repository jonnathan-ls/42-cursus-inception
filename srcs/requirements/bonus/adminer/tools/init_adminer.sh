#!/bin/bash

# Start a single foreground PHP server for Adminer.
exec php -S 0.0.0.0:8080 -t /var/www/adminer
