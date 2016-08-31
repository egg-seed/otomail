json.array! @authors do |author|
  json.id              author.id
  json.name            author.name
  json.kana            author.kana
  json.email           author.email
  json.email_enable    author.email_enable
  json.spoofed_email   author.spoofed_email
  json.forward_email   author.forward_email
  json.private_id      author.private_id
  json.send_at         author.send_at
  json.verified_email  author.verified_email?
  json.media author.media do |medium|
    json.id       medium.id
    json.name     medium.media_scaffold.name
    json.icon     medium.media_scaffold.icon
    json.email    medium.email
    json.enable   medium.enable
    json.media_scaffold_enable   medium.media_scaffold.enable
  end
end
