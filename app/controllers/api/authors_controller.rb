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

  def resource_params
    params = [:name, :email, :email_enable, :spoofed_emai, :forward_email, :private_id]
    params.require(model_sym_name).permit(*params)
  end

end
