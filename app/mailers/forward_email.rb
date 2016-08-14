class ForwardEmail < ApplicationMailer
  class << self
    def receive(raw_mail)
      # super(raw_mail)
      ActiveSupport::Notifications.instrument("receive.action_mailer") do |payload|
        mail = Mail.new(raw_mail)
        set_payload_for_mail(payload, mail)
        new.receive(mail, raw_mail)
      end
    end
  end

  def receive(mail, raw_mail)

    # 送信メールアドレス
    # 送信先に使われているメールアドレスから投稿先を取得します。

    p mail.to.first
    p '------'
    p mail.body

    author = Author.where(['authors.email=? or authors.spoofed_email=?', mail.to.first, mail.to.first] )
                 .eager_load({'media' => 'media_scaffold'}).merge(Medium.enabled).merge(MediaScaffold.enabled).first

    author.media.each do |medium|
      media_scaffold = medium.media_scaffold
      message = Message.new
      message.raw_mail = raw_mail
      message.sender = author.email_enable ? author.email : author.spoofed_email
      message.author_id = author.id
      message.medium_id = medium.id
      # 投稿先メールアドレス
      message.addressee = medium.email || media_scaffold.email
      message.return_path = author.forward_email || 'reply@otomail.jp'
      max_send_at =  Message.where(author_id: message.author_id, medium_id: message.medium_id).maximum(:send_at)
      # 前回送信した時刻と現在時刻の差 が time_span 以下だったら かつ send_at が null なら すぐメールを転送
      message.send_at = max_send_at + media_scaffold.time_span.minutes unless max_send_at.nil?
      message.save()
    end

  end

  def execute(headers = {})
    # デバッグ用
    from = headers['from'] || 'info@otomail.jp'
    to = headers['to'] || 'nasu@eggplant.org.uk'
    subject = headers['subject'] || 'Mail from Message'
    body = headers['body'] || 'test'
    reply_to = headers['reply_to'] || 'reply@otomail.jp'
    # 本文の作成
    # メール本文の禁止語句を置換します
    ng_words = NgWord.all.select(:str, :other_str)
    ng_words.each do |ng_word|
      body = body.gsub(ng_word.str, ng_word.other_str);
    end


    headers = {}
    headers['subject'] = 'Mail from Message'
    headers['from'] = sender
    headers['reply_to'] = author.forward_email || 'reply@otomail.jp'

    is_send = false
    # 承認されていないメール
    rejected_emails = {}

    # 承認メールを送信する



    # subject, body, from, to, return_to
    mail(
        content_type: 'text/html',
        from: from,
        to:      to,
        subject: subject,
        body: body,
        reply_to: reply_to
    )
  end
end
