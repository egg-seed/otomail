# Otomail 開発用 README（Docker + Ridgepole）

![alt text](public/image.png)

このドキュメントは、過去のVagrantのバージョンを Docker 環境で動くようにし Otomail を起動・開発するための手順を最新化したものです。

## 構成（主要スタック）
- Ruby 3.4 / Rails 8.0
- DB: MySQL 8（Docker コンテナ）
- マイグレーション: Ridgepole（`db/schemafile.rb`）
- コンテナオーケストレーション: Docker Compose v2（`docker compose`）

## クイックスタート（Docker）
1) リポジトリ取得
```powershell
git clone https://github.com/egg-seed/otomail.git
cd otomail
```

2) 起動（初回はイメージのビルドが走ります）
```powershell
docker compose up -d
```

3) アクセス
- http://localhost:3000

### 補足: 起動時のDBセットアップ
- `web` コンテナの `entrypoint.sh` は以下を自動実行します（development 環境のみ）。
	- `bundle exec rails db:create`
	- `bundle exec ridgepole -c config/database.docker.yml -E development --apply -f db/schemafile.rb`
	- `bundle exec rails db:seed`
- DB の起動待ちは TCP で行い、自己署名証明書の影響を受けないようにしています。
- アプリ接続は `DATABASE_URL` で TLS を無効化（`ssl_mode=DISABLED`）しています（ローカル開発向けの簡易設定）。

## よく使うコマンド
- ログの確認
```powershell
docker compose logs -n 200 web
docker compose logs -n 200 db
```

- 停止/再起動
```powershell
docker compose down
docker compose up -d
```

- Gem を更新した場合（再ビルド）
```powershell
docker compose build web
docker compose up -d
```

- テスト実行（RSpec）
```powershell
docker compose exec web bundle exec rspec
```

## Ridgepole の使い方（手動）
- 変更を適用
```powershell
docker compose exec web bundle exec ridgepole -c config/database.docker.yml -E development --apply -f db/schemafile.rb
```

- ドライラン（差分プレビュー）
```powershell
docker compose exec web bundle exec ridgepole -c config/database.docker.yml -E development --apply -f db/schemafile.rb --dry-run
```

- 主キー変更も含めて適用（必要時のみ）
```powershell
docker compose exec web bundle exec ridgepole -c config/database.docker.yml -E development --apply -f db/schemafile.rb --allow-pk-change
```

- 別環境（例: test）に適用
```powershell
docker compose exec web bundle exec ridgepole -c config/database.docker.yml -E test --apply -f db/schemafile.rb
```

## データベース設定について
- Docker 開発環境の接続設定は `config/database.docker.yml` を使用します。
- `docker-compose.yml` の `web` サービスに `DATABASE_URL`（`mysql2://otomail:password@db:3306/otomail_development?ssl_mode=DISABLED`）を設定しています。
- リポジトリの `config/database.yml` はローカル（SQLite 等）向け設定が含まれますが、Docker 環境では使用しません。

## トラブルシューティング
- web が「Waiting for database...」から進まない
	- DB が起動しているか確認:
		```powershell
		docker compose ps
		docker compose logs -n 200 db
		```
	- ネットワーク疎通や MySQL 応答確認（例）:
		```powershell
		docker compose run --rm --entrypoint sh web -lc "mysql -h db -P 3306 -u otomail -ppassword -e 'SELECT 1;'" 
		```
	- それでも解消しない場合は、一度 `docker compose down` → `docker compose up -d` を実施。

- Ridgepole の警告: Primary key の差分
	- `allow_pk_change=false` が既定のため警告のみで変更は適用されません。
	- 主キー定義を変更したい場合は、影響を理解した上で `--allow-pk-change` を付けて適用してください。

- TLS/SSL の検証エラー（自己署名）
	- ローカル開発では `ssl_mode=DISABLED` を設定済みです。TLS を使いたい場合は、MySQL サーバー証明書とクライアント信頼設定を整え、`DATABASE_URL` から `ssl_mode=DISABLED` を外してください。

## Windows/WSL メモ
- このREADMEのコマンドは PowerShell を想定しています（`docker compose` でハイフンなし）。
- WSL パス（例: `\\wsl.localhost\Ubuntu\home\...`）のままでも Docker Desktop を使って動作します。
- 連続コマンドは PowerShell では `;` で連結できます。

## 開発フローの基本（Ridgepole）
1) スキーマを更新: `db/schemafile.rb` を編集
2) 差分確認（任意）:
```powershell
docker compose exec web bundle exec ridgepole -c config/database.docker.yml -E development --apply -f db/schemafile.rb --dry-run
```
3) 適用:
```powershell
docker compose exec web bundle exec ridgepole -c config/database.docker.yml -E development --apply -f db/schemafile.rb
```
4) モデル/バリデーション等を実装 → 画面/テストで確認

## DB の作り直し（初期化）
破壊的操作のため十分注意してください。
```powershell
docker compose exec web bundle exec rails db:drop
docker compose exec web bundle exec rails db:create
docker compose exec web bundle exec ridgepole -c config/database.docker.yml -E development --apply -f db/schemafile.rb
docker compose exec web bundle exec rails db:seed
```

## テスト/静的解析/セキュリティ
- RSpec（テスト）
```powershell
docker compose exec web bundle exec rspec
```
- RuboCop（Lint）
```powershell
docker compose exec web bundle exec rubocop
```
- Brakeman（脆弱性静的解析）
```powershell
docker compose exec web bundle exec brakeman
```

## 環境変数とカスタマイズ
- Web: `docker-compose.yml` 内の `web.environment.DATABASE_URL` を編集すると接続先/DB名を変更できます。
- DBコンテナ: `docker-compose.yml` の `db.environment`（`MYSQL_DATABASE`, `MYSQL_USER`, `MYSQL_PASSWORD`）を変更可能です。
- Rails 環境切替: `web` サービスの `RAILS_ENV` を `development`/`test`/`production` に設定してください（本READMEは開発環境前提）。

## デプロイ（メモ）
- 本リポジトリは Capistrano 設定（`config/deploy.rb`）を含み、Ridgepole 実行のマッピングが定義されています。運用環境への反映方法は別途オペレーション手順に従ってください。

