require 'csv'
CSV.generate({row_sep: "\r\n", encoding: Encoding::CP932}) do |csv|
  column_names = %w(ID 名前 メールアドレス 投稿先 送信日時)
  csv << column_names
  @authors.each do |author|
    csv << [
        author.id,
        author.name,
        author.email,
        author.media.map{|m|m.media_scaffold.icon}.join(','),
        author.send_at
    ]
  end
end

