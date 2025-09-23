#!/bin/bash
set -e

# DATABASE_URL から接続情報を抽出（例: mysql2://user:pass@host:3306/dbname）
if [ -n "${DATABASE_URL:-}" ]; then
    eval "$(ruby -ruri -e 'u=URI(ENV["DATABASE_URL"]); puts("export DB_HOST=#{u.host}"); puts("export DB_PORT=#{u.port || 3306}"); puts("export MYSQL_USERNAME=#{u.user}"); puts("export MYSQL_PASSWORD=#{u.password}")')"
fi

# 既定値
: "${DB_HOST:=db}"
: "${DB_PORT:=3306}"

# データベースが利用可能になるまで待機（TCPベース）
echo "Waiting for database at ${DB_HOST}:${DB_PORT}..."
attempt=0
until bash -c ">/dev/tcp/$DB_HOST/$DB_PORT" 2>/dev/null; do
    attempt=$((attempt+1))
    if [ "$attempt" -ge 120 ]; then
        echo "Timed out waiting for database after ${attempt}s" >&2
        exit 1
    fi
    sleep 1
done
echo "Database is ready!"

# データベースのセットアップ
if [ "$RAILS_ENV" = "development" ]; then
    echo "Setting up database..."
    bundle exec rails db:create
    bundle exec ridgepole -c config/database.docker.yml -E development --apply -f db/schemafile.rb
    bundle exec rails db:seed
fi

# Railsサーバーを起動
exec "$@"
