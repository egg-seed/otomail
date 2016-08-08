require 'csv'
column_names = %w(private_id name kana email spoofed_email forward_email id send_at)
CSV.generate({row_sep: "\r\n", headers:true, encoding: Encoding::CP932}) do |csv|
  headers = []
  @authors.first.media.select(:id).count.times do | index |
    headers << "medium_id_#{index +1}"
    headers << "media_scaffold_id_#{index +1}"
    headers << "media_scaffold_icon_#{index +1}"
    headers << "medium_email_#{index +1}"
    headers << "medium_enable_#{index +1}"
    headers << "medium_scaffold_enable_#{index +1}"
  end
  # ヘッダー行
  csv << column_names + headers

  @authors.each do |author|
    raw = []
    column_names.each do |column|
      raw << author[column]
    end
    author.media.each do |medium|
      raw << medium.id
      raw << medium.media_scaffold.id
      raw << medium.media_scaffold.icon
      raw << medium.email
      raw << (medium.enable ? 1:0)
      raw << (medium.media_scaffold.enable ? 1:0)
    end
    csv << raw
  end
end
