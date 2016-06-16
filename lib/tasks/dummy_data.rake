desc '【otomail】サンプルデータ投入'
namespace :dummy_data do
  desc 'テストデータを投入します'

  task :import => :environment do
    # データを消去
    Author.delete_all
    Medium.delete_all
    MediaScaffold.delete_all
    NgWord.delete_all

    # 作成：マスタデータ
    10.times.each do
      begin
        FactoryGirl.create(:ng_word)
        FactoryGirl.create(:media_scaffold)
      rescue ActiveRecord::RecordInvalid => exception
        puts "error, #{exception.message}"
        redo
      end
    end

    150.times.each do
      begin
        FactoryGirl.create(:author)
      rescue ActiveRecord::RecordInvalid => exception
        puts "error, #{exception.message}"
        redo
      end
    end
  end
end
