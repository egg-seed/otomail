# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.0].define(version: 0) do
  create_table "authors", charset: "utf8mb3", comment: "投稿者：メールで投稿", force: :cascade do |t|
    t.string "name", null: false
    t.string "kana", comment: "振り仮名：名前のソートに使用する"
    t.string "email", limit: 320, null: false
    t.boolean "email_enable", default: true, comment: "フラグ： メールアドレスをそのまま使用するかどうかを設定。デフォルトはtrue（使用する）。falseの場合は spoofed_email を使用する。"
    t.string "spoofed_email", comment: "なりすまし用メールアドレス（Return-Path相当）"
    t.string "forward_email", comment: "ショップアドレス：ユーザが投稿システムにメールを送信したらこのメールアドレスにも転送する"
    t.string "private_id", limit: 64, comment: "内部ID: IDが空欄の場合は1から自動生成(IDと一致) 入力は英数のみで重複は不可"
    t.string "send_at", comment: "最終メッセージ送信時刻"
    t.boolean "sent_auth_mail", default: false, comment: "Amazonからの認証メールを送信したら真"
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  create_table "media", charset: "utf8mb3", force: :cascade do |t|
    t.string "email", comment: "投稿先のメールアドレス, デフォルト値は media_scaffoldsの emailの値と一致する"
    t.bigint "author_id", comment: "日記（メール）の投稿ユーザ"
    t.integer "media_scaffold_id"
    t.boolean "enable", default: true, comment: "有効・無効フラグ, デフォルト値は media_scaffoldsの enableの 値と一致する"
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  create_table "media_scaffolds", charset: "utf8mb3", force: :cascade do |t|
    t.string "name", null: false
    t.string "icon", null: false
    t.integer "time_span", limit: 3, default: 0, comment: "メールの送信間隔 - 連続投稿の場合はtime_spanの間隔を見て投稿する。"
    t.bigint "max_characters", default: 0
    t.string "email"
    t.boolean "enable", default: true, comment: "このフラグを無効にした時は関連するmediaのデータも無効となる。削除も同様の処理となる。"
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  create_table "messages", charset: "utf8mb3", force: :cascade do |t|
    t.text "raw_mail", size: :long, null: false, collation: "utf8mb4_bin"
    t.string "sender", null: false, comment: "差し出し人"
    t.string "addressee", null: false, comment: "受信者"
    t.string "return_path", comment: "エラーメールの宛先"
    t.datetime "send_at", null: false, comment: "メッセージ送信時刻：デフォルトは現在時刻 mediaテーブルのtime_spanを見て送信時刻の調整を行う"
    t.boolean "completed", default: false, comment: "フラグ： メール送信完了フラグ ※ 原則は送信したら削除する"
    t.bigint "author_id", null: false, comment: "日記（メール）の投稿者 ※ 使用しないと思われるが念の為保存"
    t.bigint "medium_id", null: false, comment: "メディア(投稿先)ID"
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  create_table "ng_words", charset: "utf8mb3", force: :cascade do |t|
    t.string "str", limit: 64, null: false
    t.string "other_str", limit: 64, null: false
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  create_table "users", charset: "utf8mb3", comment: "管理者:ログイン可能なユーザを定義", force: :cascade do |t|
    t.string "name", null: false, comment: "ログインのIDとして使用。 半角英数 + 記号のみ入力可能"
    t.string "email", limit: 320, null: false
    t.string "role", comment: "役割： admin: 閲覧 + 登録 + 削除, write: 閲覧 + 登録, read:閲覧（のみ）"
    t.string "password_digest", null: false, comment: "仮登録の状態が存在するのでnullを許可する"
    t.datetime "created_at"
    t.datetime "updated_at"
  end
end
