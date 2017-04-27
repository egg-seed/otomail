namespace :received_emails do
  desc 'メールを受け取り、指定された投稿先へ転送します'

  task delivery: :environment do
    logger = Logger.new(STDOUT)
    logger.info('---- 転送スクリプト開始 -----')
    is_send = false
    # 承認されていないメール
    rejected_emails = {}
    messages = Message.past.not_send
    messages.each do |message|
      author = Author.find(message.author_id)
      begin
        ForwardEmail.execute(message).deliver_now
        is_send = true
        message.completed = true
        message.save()
      rescue Aws::SES::Errors::MessageRejected => e
        p e.message
        /^([\w\s\-.]+):\s?(.+)$/ =~ e.message
        rejected_emails[$2] = 1 unless author.sent_auth_mail
        # TODO: 保存すべき？
        # author.sent_auth_mail = true
        is_send = false
      end
      # send_at (最新(last)送信時刻)を設定 （一度でも送信が成功したら）
      if is_send
        logger.info("#{message.author_id}: 送信時刻を設定 ")
        author.send_at = Time.zone.now
        author.save()
      end
    end
    # MessageRejected されたメールには 認証メールを送信する
    client = Aws::SES::Client.new()
    rejected_emails.keys.each do |rejected_email|
      logger.info("#{rejected_email}: 承認メールを送信")
      client.verify_email_address({email_address: rejected_email})
    end

    logger.info('---- 転送スクリプト終了 -----')
  end
end