namespace :messages do
  desc "引数で指定した日数以前のメールデータを削除する"
  task :delete, %w(date)  => :environment do |_task, args|
    Message.where(Message.arel_table[:created_at].lteq "#{(Date.today - args.date.to_i).to_s} 23:59:59").where(completed: true).delete_all
  end
end
