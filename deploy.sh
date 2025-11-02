#!/bin/bash

# ===================================
# Laravel Deployment Script
# ===================================
# Usage:
#   chmod +x deploy.sh
#   ./deploy.sh
# ===================================

APP_DIR="/var/www/app"        # application directory
PHP_BIN="/usr/bin/php"        # path to PHP (check with: which php)
USER="www-data"               # web server user (nginx/apache)
BRANCH="main"                 # branch to deploy

echo "Starting Laravel deployment..."
cd $APP_DIR || { echo "Error: Directory $APP_DIR does not exist."; exit 1; }

echo "Enabling maintenance mode..."
$PHP_BIN artisan down || { echo "Warning: Failed to enable maintenance mode."; }

echo "Fetching latest code..."
git fetch origin $BRANCH
git reset --hard origin/$BRANCH

echo "Installing dependencies..."
composer install --no-dev --optimize-autoloader

echo "Running database migrations..."
$PHP_BIN artisan migrate --force

echo "Clearing cache..."
$PHP_BIN artisan optimize:clear

echo "Rebuilding cache..."
$PHP_BIN artisan config:cache
$PHP_BIN artisan route:cache
$PHP_BIN artisan view:cache

echo "Setting file permissions..."
chown -R $USER:$USER storage bootstrap/cache
chmod -R 775 storage bootstrap/cache

echo "Disabling maintenance mode..."
$PHP_BIN artisan up || { echo "Warning: Failed to disable maintenance mode."; }

echo "Deployment completed successfully."

