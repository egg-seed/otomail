require 'csv'

class Api::AuthorsController < ApplicationController
  include ::Api
  skip_before_action :set_resources
  skip_before_action :set_resource, only: [:show]

  def index
    @authors = Author.eager_load({ 'media' => 'media_scaffold' })
  end

  def show
    @author = Author
              .eager_load({ 'media' => 'media_scaffold' })
              .find_by(id: params[:id])
  end

  def import
    authorize! :destroy, Author
    authors = []
    errors = []

    private_id = Author.maximum('id') || 0
    File.open(params[:import_file].path, 'rb:CP932:UTF-8', undef: :replace) do |f|
      CSV.new(f, headers: true).each_with_index do |row, number|
        pair_data = [row.headers, row.fields].transpose
        table = Hash[pair_data.reject { |a| a[0].nil? }]
        not_save_columns = %w[created_at updated_at send_at]
        table_to_hash = table.to_hash
        media = []

        author = if table_to_hash['id'].present?
                   Author.find_by(id: table_to_hash['id']) || next
                 else
                   Author.new
                 end

        if table_to_hash['private_id'].blank?
          private_id += 1
          table_to_hash['private_id'] = private_id
        end

        table_to_hash['email_enable'] = table_to_hash['spoofed_email'].nil?

        table_to_hash.each do |field, value|
          next unless (field_and_index = field.scan(/(media_scaffold_id)_([\d\-]+)/)).present?

          index = field_and_index[0][1]
          not_save_columns += %W[
            medium_id_#{index}
            media_scaffold_id_#{index}
            media_scaffold_icon_#{index}
            medium_email_#{index}
            medium_enable_#{index}
            medium_scaffold_enable_#{index}
          ]

          next if value.blank?

          media << {
            id: table_to_hash["medium_id_#{index}"],
            media_scaffold_id: value,
            email: table_to_hash["medium_email_#{index}"],
            enable: table_to_hash["medium_enable_#{index}"]
          }
        end

        table_to_hash = table_to_hash.slice(*table_to_hash.except(*not_save_columns).keys)
        table_to_hash['media_attributes'] = media

        author.attributes = table_to_hash
        errors << [number + 2, author.errors.full_messages] unless author.valid?
        authors << author
      end
    end

    if errors.present?
      Rails.logger.info(errors)
      render json: { errors: errors }, status: :bad_request
    else
      authors.each(&:save)
      message = "#{authors.count}行 更新しました"
      render json: { message: message }, status: :ok
    end
  end

  def valid_unique
    author_scope = Author
    author_scope = author_scope.where.not(id: params[:author][:id]) if params[:author][:id].present?

    if author_scope.where(resource_params).exists?
      head :internal_server_error
    else
      head :ok
    end
  end

  def resource_params
    params.require(model_sym_name)
          .permit(:name, :kana, :email, :email_enable, :spoofed_email, :forward_email, :private_id,
                  media_attributes: [:id, :email, :enable, :media_scaffold_id])
  end
end
