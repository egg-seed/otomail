namespace :received_emails do
  desc 'メールを受け取り、指定された投稿先へ転送します'
  task delivery: :environment do
    # TODO: ログ出力

    # ------ デバッグ用 ------
    # メール本文（投稿内容）
    body = ''
    # 送信メールアドレス
    sender_address = Author.first.email
    # ------ デバッグ用 ------

    # 本文の作成
    # メール本文の禁止語句を置換します
    ng_words = NgWord.all.select(:str, :other_str)
    ng_words.each do |ng_word|
      body = body.gsub(ng_word.str, ng_word.other_str);
    end

    author = Author.where(['authors.email=? or authors.spoofed_email=?', Author.first.email, Author.first.email] )
                 .eager_load({'media' => 'media_scaffold'}).merge(Medium.enabled).merge(MediaScaffold.enabled).first


    author.media.each do |medium|
      media_scaffold = medium.media_scaffold
      contents = body[0..media_scaffold.max_characters-1]
      # 投稿先メールアドレス
      addressee = author.email || media_scaffold.email
      # 前回送信した時刻と現在時刻の差 が time_span 以下だったら かつ
      if author.send_at.nil? || DateTime.now.to_time - author.send_at >= media_scaffold.time_span * 60
        # すぐメールを転送
        # send_at (最新(last)送信時刻)を設定
      else
        # キューに入れる
      end

    end
    # 宛名 と 宛先を設定
    # :email => :string,
    #     :email_enable => :boolean,
    #     :spoofed_email => :string,
    #     :forward_email => :string,
    # 送信先に使われているメールアドレスから投稿先を取得します。

    # authors テーブルのsend_at を見て送信時刻を調整



  end

end