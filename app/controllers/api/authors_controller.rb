require 'csv'
class Api::AuthorsController < ApplicationController
  include ::Api
  skip_before_action :set_resources
  skip_before_action :set_resource, only:[:show]

  def index
    #TODO: 送信時刻
    @authors = Author.eager_load({'media' => 'media_scaffold'})
                   #.merge(MediaScaffold.enabled)
  end

  def show
    @author = Author.eager_load({'media' => 'media_scaffold'}).where(id: params[:id]).first
                  # .merge(MediaScaffold.enabled)
  end

  def import
    authorize! :destroy, resource
    authors = []
    # CSV 読み取り
    # システムIDの調整
    private_id = Author.maximum('id')
    open(params[:import_file].path, 'rb:CP932:UTF-8', undef: :replace) do |f|
      CSV.new(f, headers:true).each_with_index do |row, index|
        author = Author.new()
        # CSVの行情報をHASHに変換
        pair_data = [row.headers, row.fields].transpose

        table = Hash[pair_data.reject{ |a| a[0].nil? }]



        # media
        # header = nil → media
        # 108,occaecati,damien@example.org,1
        media_data = pair_data.select{ |a| a[0].nil? }.map{|a| a[1]}

        media = []
        media_data.each do |row|
          value = row.split(',').map { |a| a.strip }
          if value[0].present?
            medium = Medium.where(media_scaffold_id: value[0])
          else
            medium = Medium
          end
          medium = medium.where(author_id: table['id']) if table['id'].present?
          medium.first.email = value[2]
          medium.first.enable = value[3]
          media << medium.first
        end

        # Bad リクエスト（パラメータ エラー）400
        # :id
        # :name => nil,
        # :kana => nil,
        # :email => nil,
        # :email_enable => true,
        # :spoofed_email => nil,
        # :forward_email => nil,
        # :private_id => "883",

        not_save_columns = %w(created_at updated_at send_at)
        table_to_hash = table.to_hash
        unless table_to_hash['id'].nil?
          author = Author.find(table_to_hash['id'])
        end

        author.media = media if media.present?

        # システムID が重複するのを調整
        if table_to_hash['private_id'].nil?
          private_id += 1
          table_to_hash['private_id'] = private_id
        end
        if table_to_hash['spoofed_email'].nil?
          table_to_hash[:email_enable] = true
        else
          table_to_hash[:email_enable] = false
        end

        p  *table_to_hash.except(*not_save_columns).keys

        p '----------'

        p table_to_hash.slice(
            *table_to_hash.except(*not_save_columns).keys)

        # ユーザー情報更新
        author.attributes = table_to_hash.slice(
            *table_to_hash.except(*not_save_columns).keys)

        # p author.attributes
        render json: {'errors' => [index+1, author.errors.full_messages]}.to_json, status: :bad_request and return unless author.valid?

        authors << author
      end
    end

    authors.map{|author| author.save()}

    message = "#{authors.count}行 更新しました"

    render json: {'message' => message}.to_json, status: :ok

    # result = Author.import authors, :on_duplicate_key_update=>{ :id=> :id }, recursive: true
    # # 最後の関門 failed_instances が 存在したらエラーで返す
    # if result.failed_instances.present?
    #   messages = 'インポート処理の途中で何らかのエラーが発生しました。'
    #   render json: {'errors' => messages}.to_json, status: :internal_server_error
    # else
    #   message = "#{result.num_inserts}行 更新しました"
    #   render json: {'message' => message}.to_json, status: :ok
    # end
  end

  def valid_unique()
    if Author.where(resource_params).count('id') == 0
      render nothing: true, status: 200
    else
      render nothing: true, status: 500
    end
  end

  def resource_params
    # "name"=>"田渕", "icon"=>"cumque", "email"=>"roscoe.mann@example.org", "enable"=>true
    # params = [:name, :email, :email_enable, :spoofed_emai, :forward_email, :private_id]
    params.require(model_sym_name).
        permit(:name, :kana, :email, :email_enable, :spoofed_email, :forward_email, :private_id,
               media_attributes: [:id, :email, :enable, :media_scaffold_id]
        )
  end

end
