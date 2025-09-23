# Docker環境でのOtomail起動方法

## 前提条件
- Docker
- Docker Compose

## 起動手順

1. リポジトリをクローン
```bash
git clone https://github.com/egg-seed/otomail.git
cd otomail
git checkout rails8-compatibility-fix
```

2. Docker環境を起動
```bash
docker-compose up -d
```

3. データベースのセットアップ（初回のみ）
```bash
docker-compose exec web bundle exec rails db:create db:migrate db:seed
```

4. アプリケーションにアクセス
http://localhost:3000

## 停止方法
```bash
docker-compose down
```

## ログの確認
```bash
docker-compose logs web
docker-compose logs db
```

## トラブルシューティング

### データベース接続エラーの場合
```bash
docker-compose down
docker-compose up -d db
# DBが起動するまで少し待つ
docker-compose up -d web
```

### Gemfileを変更した場合
```bash
docker-compose build web
docker-compose up -d
```

## 注意事項
- 本設定はRails 8対応版です
- activerecord-mysql-awesomeは削除されています
- capistrano-rbenvのバージョンは2.2に固定されています
