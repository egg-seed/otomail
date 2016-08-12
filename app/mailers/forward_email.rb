class ForwardEmail < ApplicationMailer
  def execute(headers = {})
    # デバッグ用
    from = headers['from'] || 'info@otomail.jp'
    to = headers['to'] || 'nasu@eggplant.org.uk'
    subject = headers['subject'] || 'Mail from Message'
    body = headers['body'] || 'test'
    reply_to = headers['reply_to'] || 'reply@otomail.jp'

    # subject, body, from, to, return_to
    mail(
        from: from,
        to:      to,
        subject: subject,
        body: body,
        reply_to: reply_to
    )
  end
end
