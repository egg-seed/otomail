namespace :received_emails do
  desc 'メールを受け取り、指定された投稿先へ転送します'
  task delivery: :environment do
    # TODO: ログ出力
    # ------ デバッグ用 ------
    # メール本文（投稿内容）
    body = 'test'
    # 送信メールアドレス
    # 送信先に使われているメールアドレスから投稿先を取得します。
    addressee = Author.first.email_enable ? Author.first.email : Author.first.spoofed_email
    # ------ デバッグ用 ------
    # 本文の作成
    # メール本文の禁止語句を置換します
    ng_words = NgWord.all.select(:str, :other_str)
    ng_words.each do |ng_word|
      body = body.gsub(ng_word.str, ng_word.other_str);
    end

    author = Author.where(['authors.email=? or authors.spoofed_email=?', addressee, addressee] )
                 .eager_load({'media' => 'media_scaffold'}).merge(Medium.enabled).merge(MediaScaffold.enabled).first

    is_send = false
    # 承認されていないメール
    rejected_emails = {}
    headers = {}
    headers['subject'] = 'Mail from Message'
    headers['from'] = addressee
    headers['reply_to'] = author.forward_email || 'reply@otomail.jp'

    author.media.each do |medium|
      media_scaffold = medium.media_scaffold
      headers['body'] = body[0..media_scaffold.max_characters-1]
      # 投稿先メールアドレス
      headers['to'] = author.email || media_scaffold.email
      # 前回送信した時刻と現在時刻の差 が time_span 以下だったら かつ send_at が null なら すぐメールを転送
      if author.send_at.nil? || DateTime.now.to_time - author.send_at >= media_scaffold.time_span * 60
        begin
          ForwardEmail.execute(headers).deliver_now
          is_send = true
        rescue Aws::SES::Errors::MessageRejected => e
          /^([\w\s\-.]+):\s?(.+)$/ =~ e.message
          rejected_emails[$2] = 1
          # p e.message
        end
      else
        # キューに入れる
        # authors テーブルのsend_at を見て送信時刻を調整
      end
    end
    # MessageRejected されたメールには 認証メールを送信する
    client = Aws::SES::Client.new()
    rejected_emails.keys.each do |rejected_email|
      p rejected_email
      client.verify_email_address({email_address: rejected_email})
    end
    # send_at (最新(last)送信時刻)を設定 （一度でも送信が成功したら）
    if is_send
      author.send_at = Time.now
      author.save()
    end
  end
end