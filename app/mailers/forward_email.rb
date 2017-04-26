require 'nkf'
class ForwardEmail < ApplicationMailer
  default :charset => 'utf-8'
  class << self
    def receive(raw_mail)
      ActiveSupport::Notifications.instrument('receive.action_mailer') do |payload|
        # raw_mail
        mail = Mail.new(raw_mail)
        set_payload_for_mail(payload, mail)
        new.receive(mail, raw_mail)
      end
    end
  end

  def receive(mail, raw_mail)
    author = Author.where(['authors.email=? or authors.spoofed_email=?', mail.from.first, mail.from.first] )
                 .eager_load({'media' => 'media_scaffold'}).merge(Medium.enabled).merge(MediaScaffold.enabled).first

    return if author.nil?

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
      message.send_at = if max_send_at.nil? || Time.now - (max_send_at + media_scaffold.time_span.minutes.minutes) >= 0
                            Time.now
                        else
                          max_send_at + media_scaffold.time_span.minutes
                        end
      message.save()
    end
  end

  def execute(message)
    mail = Mail.new(message.raw_mail)
    #multipart = true
    if mail.multipart?
      if mail.text_part.present?
        charset = mail.text_part.charset
        body = encoding(mail.text_part, charset)
      end

      if mail.html_part.present?
        charset = mail.html_part.charset
        html_body = encoding(mail.html_part, charset)
      end

      if mail.attachments.present?
        mail.attachments.each do |attachment|
          attachments[attachment.filename] = {
              content: attachment.body.decoded,
              content_type: attachment.content_type.match(/\A([^;]+);(.*)\z/)[1],
              content_disposition:  attachment.has_content_id? ? attachment.content_disposition : "ATTACHMENT; filename=#{attachment.filename}",
              transfer_encoding: :binary,
              content_id: attachment.content_id
          }
        end
      end
    else
      charset = mail.charset
      body = encoding(mail, charset)
    end

    if body.present?
      ng_words = NgWord.all.select(:str, :other_str)
      ng_words.each do |ng_word|
        body = body.gsub(ng_word.str, ng_word.other_str)
      end
      # 最大文字長で切り捨て
      max_characters = message.medium.media_scaffold.max_characters-1
      body = body[0..max_characters]
    end

    from = message.sender
    to = message.addressee
    subject = mail.header[:subject].nil?? '無題': NKF.nkf('-mw', mail.header[:subject].value)
    reply_to = message.return_path || 'reply@otomail.jp'
    # デバッグ用
    # from = 'nasu@eggplant.org.uk'
    # to = 'nasu@eggplant.org.uk'
    # to = 'b-e12d11603ec0@blogcms.jp'
    # subject, body, from, to, return_to
    # p html_body
    #p body
    mail(
        # charset: 'iso-2022-jp',
        charset: 'utf-8',
        from: from,
        to:      to,
        subject: subject,
        # text_part: mail.text_part,
        # html_part: mail.html_part,
        # body: body,
        reply_to: reply_to
    ) do |format|
      if html_body.present?
        format.html {
          render text: html_body
        }
      end
      if body.present?
        format.text {
          render text: body
        }
      end
      if html_body.blank? && body.blank?
        format.text {
          render text: body
        }
      end
    end
  end

  # TODO: 以下は 念の為に残してる

  # def execute(message)
  #
  #     #       attachments[part.filename] = {
  #     #           content: part.body.decoded,
  #     #           # transfer_encoding: :binary
  #     #       }
  #
  #   # if mail.multipart?
  #   #   # mail.parts[0].mime_type
  #   #   # => "multipart/related"
  #   #   # mail.parts[0].parts[0].mime_type
  #   #   # => "multipart/alternative"
  #   #   # mail.parts[0].parts[0].part[0].body.decoded.to_s.force_encoding('utf-8')
  #   #   # => "こんにちわ\n\n今向かっています\n\n待ってて下さいね\n"
  #   #
  #   #
  #   #
  #   #   mail.parts.each do |part|
  #   #     if part.mime_type == 'multipart/related'
  #   #       part.parts do |part_1|
  #   #         if part_1.attachment?
  #   #           attachments[part_1.filename] = {
  #   #               content: part_1.body.decoded,
  #   #               # transfer_encoding: :binary
  #   #           }
  #   #         elsif part.mime_type == 'text/plain'
  #   #           charset = part.charset
  #   #           body += encoding(part.body, charset)
  #   #         elsif part_1.mime_type == 'multipart/alternative'
  #   #
  #   #         end
  #   #       end
  #   #     # text/plain のみ 追加
  #   #     elsif part.text?
  #   #       if part.mime_type == 'text/plain'
  #   #         charset = part.charset
  #   #         body += encoding(part.body, charset)
  #   #       end
  #   #     # 添付ファイル
  #   #     elsif part.attachment?
  #   #       attachments[part.filename] = {
  #   #           content: part.body.decoded,
  #   #           # transfer_encoding: :binary
  #   #       }
  #   #     end
  #   #   end
  #   # else
  #   #   charset = mail.charset
  #   #   body = encoding(mail.body, charset)
  #   #
  #   # end
  #
  #
  #   # 本文の作成
  #   # メール本文の禁止語句を置換します
  #
  #   # p body
  #
  #   # デバッグ用
  #
  #
  # end

  private

  def encoding(mail_part, charset = 'utf-8')
    #mail_body = mail_part.body.raw_source
    #case mail_part.content_transfer_encoding
    #  when 'base64';
    #    return mail_body.unpack('m').first.force_encoding(charset).encode(charset)
    #  when 'quoted-printable';
    #    return mail_body.unpack('M').first.force_encoding(charset).encode(charset)
    #end

    #return mail_body if charset.downcase == 'utf-8'
    mail_body = case mail_part.content_transfer_encoding
                  when 'base64', 'quoted-printable'
                    mail_part.body.decoded
                  else
                    mail_part.body.raw_source
                end

    utf8_encode(mail_body)
    #mail_part.body.raw_source if charset.downcase == 'utf-8'
    #utf8_encode(mail_part.body.raw_source)
  end

  def utf8_encode(str)
    NKF.nkf('-w', str)
  end

end

