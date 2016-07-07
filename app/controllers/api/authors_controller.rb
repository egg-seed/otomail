require 'csv'
class Api::AuthorsController < ApplicationController
  include ::Api
  skip_before_action :set_resources
  skip_before_action :set_resource, only:[:show]

  def index
    #TODO: 送信時刻
    @authors = Author.eager_load({'media' => 'media_scaffold'}).merge(MediaScaffold.enabled)
  end

  def show
    @author = Author.eager_load({'media' => 'media_scaffold'}).where(id: params[:id]).merge(MediaScaffold.enabled).first
  end

  def import
    authorize! :destroy, resource
    authors = []
    # CSV 読み取り
    open(params[:import_file].path, 'rb:CP932:UTF-8', undef: :replace) do |f|
      CSV.new(f, headers:true).each_with_index do |row, index|
        author = Author.new()
        # CSVの行情報をHASHに変換
        table = Hash[[row.headers, row.fields].transpose]


        # ユーザー情報更新
        author.attributes = table.to_hash.slice(
            *table.to_hash.except(:created_at, :updated_at).keys)

        render json: {'errors' => [index+1, author.errors.full_messages]}.to_json, status: :bad_request and return unless author.valid?
      end
    end





    authors << author

    result = Author.import authors, :on_duplicate_key_update=>{ :id=> :id }

    # Bad リクエスト（パラメータ エラー）400
    # :id
    # :name => nil,
    # :kana => nil,
    # :email => nil,
    # :email_enable => true,
    # :spoofed_email => nil,
    # :forward_email => nil,
    # :private_id => "883",

    # 最後の関門 failed_instances が 存在したらエラーで返す
    if result.failed_instances.present?
      messages = 'インポート処理の途中で何らかのエラーが発生しました。'
      render json: {'errors' => messages}.to_json, status: :internal_server_error
    else
      message = "#{result.num_inserts}行 更新しました"
      render json: {'message' => message}.to_json, status: :ok
    end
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
