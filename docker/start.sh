#!/bin/sh
set -e
cd /var/www/html

# APP_KEY otomatis bila belum diisi di Render
if [ -z "$APP_KEY" ]; then
  export APP_KEY="$(php artisan key:generate --show)"
fi

# SQLite di disk sementara: database dibuat ulang + data dummy tiap container start
touch database/database.sqlite
php artisan migrate:fresh --seed --force

php artisan config:cache
php artisan route:cache || true
php artisan view:cache

chown -R www-data:www-data storage bootstrap/cache database
exec apache2-foreground
