require 'open3'

namespace :db do
  namespace :dump do
    desc '送信済みのメールをS3に保存します'
    task messages: :environment do
      logger = Logger.new(STDOUT)
      logger.info('---- メッセージの バックアップ開始 -----')
      environment = Rails.env
      configuration = ActiveRecord::Base.configurations[environment]
      table_name = Message.table_name
      # 前日 かつ 送信済みのメールをバックアップ
      logger.info("---- 【#{Date.today.yesterday}】 送信済みのデータ の取得開始 -----")
      yesterday = "#{Date.today.yesterday} 23:59:59"
      cmd = "mysqldump -u #{configuration['username']} -p#{configuration['password']} -t #{configuration['database']} #{table_name} --where \"completed=true and send_at <= '#{yesterday}'\" "
      # S3 へ転送
      logger.info('---- S3 への転送開始 -----')
      s3 = Aws::S3::Resource.new(region:'ap-northeast-1')
      obj = s3.bucket('otomail').object("db/#{table_name}_#{Date.today.yesterday}.sql")
      # string data
      body = Open3.capture3(cmd)[0]
      obj.put(body: body)
      # 削除
      logger.info('---- 送信済みを削除 -----')
      Message.sent.where('send_at <= ?', yesterday).delete_all
      logger.info('---- メッセージの バックアップ終了 -----')
    end
  end
end