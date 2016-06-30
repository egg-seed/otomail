json.array! @authors do |author|
  json.id              author.id
  json.name            author.name
  json.kana            author.kana
  json.email           author.email
  json.email_enable    author.email_enable
  json.spoofed_email   author.spoofed_email
  json.forward_email   author.forward_email
  json.private_id      author.private_id
  json.send_at         author.created_at.to_s(:default)
  json.media author.media do |medium|
    json.name     medium.media_scaffold.name
    json.icon     medium.media_scaffold.icon
    json.email
    if medium.email.present?
      medium.email
    else
      medium.media_scaffold.email
    end
    json.enable   medium.enable
  end
end
