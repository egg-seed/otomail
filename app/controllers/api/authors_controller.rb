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
    p params
    render nothing: true, status: 200
    # if resource.valid?
    #   obj = resource.tap(&:save!)
    #   render json: obj, status: 201
    # else
    #   render nothing: true, status: 500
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
