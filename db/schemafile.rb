# 管理ユーザ
# - 名前
# - パスワード
# - 権限
#   - 閲覧 + 登録 + 削除
#   - 閲覧 + 登録
#   - 閲覧（のみ）
create_table 'users', comment: '管理者:ログイン可能なユーザを定義', force: :cascade, options:   'ENGINE=InnoDB DEFAULT CHARSET=utf8' do |t|
  t.string   'name',          null: false, limit: 255, comment:'ログインのIDとして使用。 半角英数 + 記号のみ入力可能'
  t.string   'email',         null: false, limit: 320
  t.string   'role',          null: true, limit: 255, comment: '役割： admin: 閲覧 + 登録 + 削除, write: 閲覧 + 登録, read:閲覧（のみ）'
  # t.string   'password',      null: true, limit: 255
  t.string   'password_digest', null: false, comment:'仮登録の状態が存在するのでnullを許可する'
  # t.string   'type' ,         limit: 20, comment: '役割： Admin: 閲覧 + 登録 + 削除, Operator: 閲覧 + 登録, Member:閲覧（のみ）'
  t.datetime 'created_at'
  t.datetime 'updated_at'
end

# ユーザ (投稿者)
# - 名前
# - メールアドレス
# - フラグ（アドレスをそのまま使う）
# - 仮想メールアドレス ※ なりすまし用（spoofed_email）

# - ショップアドレス
# - 内部ID ※ 入力は英数のみ
create_table 'authors', comment: '投稿者：メールで投稿', id: 'bigint primary key auto_increment', force: :cascade, options:   'ENGINE=InnoDB DEFAULT CHARSET=utf8' do |t|
  t.string   'name',          null: false, limit: 255
  t.string   'kana',          null: true, limit: 255, comment:'振り仮名：名前のソートに使用する'
  # メールアドレスの 最大長は 64 + 1 + 255 = 320 文字
  t.string   'email',         null: false, limit: 320
  t.boolean  'email_enable',     default: true,  comment: 'フラグ： メールアドレスをそのまま使用するかどうかを設定。デフォルトはtrue（使用する）。falseの場合は spoofed_email を使用する。'
  t.string   'spoofed_email', null: true, limit: 255, comment: 'なりすまし用メールアドレス（Return-Path相当）'
  t.string   'forward_email', null: true, limit: 255, comment: 'ショップアドレス：ユーザが投稿システムにメールを送信したらこのメールアドレスにも転送する'
  t.string   'private_id',    null: true, limit: 64, comment: '内部ID: IDが空欄の場合は1から自動生成(IDと一致) 入力は英数のみで重複は不可'
  t.string   'send_at', null: true, comment: '最終メッセージ送信時刻'
  t.datetime 'created_at'
  t.datetime 'updated_at'
end

# 投稿先（媒体） ユーザ 1 - 投稿先 n
# - 投稿先のメールアドレス ※ media_scaffolds の メールアドレスを上書き して変更可能
# - 有効・無効 ※ media_scaffolds の enableフラグを上書き して変更可能
create_table 'media', id: 'bigint primary key auto_increment', force: :cascade, options:   'ENGINE=InnoDB DEFAULT CHARSET=utf8' do |t|
  t.string   'email', null: false, limit: 255, comment: '投稿先のメールアドレス, デフォルト値は media_scaffoldsの emailの値と一致する'
  # 関連キー
  t.integer  'author_id',     limit: 8, comment: '日記（メール）の投稿ユーザ'
  #
  t.integer  'media_scaffold_id'
  # 有効
  t.boolean   'enable', default: true, comment: '有効・無効フラグ, デフォルト値は media_scaffoldsの enableの 値と一致する'
  t.datetime 'created_at'
  t.datetime 'updated_at'
end

# メッセージ
# 送信時刻 が 現在時刻以前 かつ メッセージ送信フラグ が false の時にメッセージを送信
# メッセージ件名
# メッセージ本文
# 添付ファイル
# 送信時刻
# メッセージ送信フラグ
# ユーザ（投稿者）ID
create_table 'messages', id: 'bigint primary key auto_increment', force: :cascade, options:   'ENGINE=InnoDB DEFAULT CHARSET=utf8' do |t|
  t.string   'subject',    null: false, limit: 255
  t.text     'body',       null: false, collation: 'utf8mb4_bin', limit: 65535
  t.binary   'attached_files', comment: '添付ファイル: 複数保持可能'
  t.datetime 'send_at', comment:'メッセージ送信時刻：デフォルトは現在時刻 mediaテーブルのtime_spanを見て送信時刻の調整を行う'
  t.datetime 'real_send_at', comment:'実際の送信時刻'
  t.boolean  'completed', default: false,  comment: 'フラグ： メール送信完了フラグ'
  # 作者ID
  t.integer  'author_id',           limit: 8, comment: '日記（メール）の投稿ユーザ'
  t.datetime 'created_at'
  t.datetime 'updated_at'
end

# 添付ファイル
create_table 'attached_files', comment: 'メッセージの添付ファイル', id: 'bigint primary key auto_increment', force: :cascade, options:   'ENGINE=InnoDB DEFAULT CHARSET=utf8' do |t|
  t.string   'path', limit: 2048, null: false
  # メッセージID
  t.integer  'message_id', limit:8, null: false
  t.datetime 'created_at'
  t.datetime 'updated_at'
end

# マスターデータ
# 投稿先（媒体） 雛形
# - 名称
# - アイコン名
# - メール送信間隔（time span）
# - 文字数制限
# - 投稿先のメールアドレス
create_table 'media_scaffolds', force: :cascade, options:   'ENGINE=InnoDB DEFAULT CHARSET=utf8' do |t|
  t.string   'name',          null: false, limit: 255
  t.string   'icon',          null: false, limit: 255
  t.integer  'time_span',     default: 0, limit: 3, comment:'メールの送信間隔 - 連続投稿の場合はtime_spanの間隔を見て投稿する。'
  t.integer  'max_characters',     default: 0, limit: 6
  t.string   'email',         null: false, limit: 255
  # 有効
  t.boolean   'enable', default: true, comment: 'このフラグを無効にした時は関連するmediaのデータも無効となる。削除も同様の処理となる。'
  t.datetime 'created_at'
  t.datetime 'updated_at'
end

# 禁止ワード
# 対象ワード
# 置き換えワード
create_table 'ng_words', force: :cascade, options: 'ENGINE=InnoDB DEFAULT CHARSET=utf8' do |t|
  t.string   'str',          null: false, limit: 64
  t.string   'other_str',          null: false, limit: 64
  t.datetime 'created_at'
  t.datetime 'updated_at'
end

