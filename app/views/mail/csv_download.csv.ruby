require 'csv'
CSV.generate({row_sep: "\r\n", encoding: Encoding::CP932}) do |csv|
  column_names = %w(id name kana email spoofed_email forward_email private_id send_at)
  csv << column_names
  @authors.each do |author|
    raw = []
    column_names.each do |column|
      raw << author[column]
    end

    #

    author.media.each do |medium|
      raw << medium.media_scaffold.id
      raw << medium.media_scaffold.icon
      raw << medium.email
      raw << (medium.enable ? 1:0)
      raw << (medium.media_scaffold.enable ? 1:0)

    end
    csv << raw
  end
  # csv.rewind
  # csv.headers = %w(id name kana email spoofed_email forward_email private_id send_at media)
end

