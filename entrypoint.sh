#!/bin/bash
set -e

# データベースが利用可能になるまで待機
echo "Waiting for database..."
while ! mysqladmin ping -h"$DB_HOST" --silent; do
    sleep 1
done
echo "Database is ready!"

# データベースのセットアップ
if [ "$RAILS_ENV" = "development" ]; then
    echo "Setting up database..."
    bundle exec rails db:create db:migrate db:seed
fi

# Railsサーバーを起動
exec "$@"
