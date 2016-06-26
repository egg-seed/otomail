module Api
  extend ActiveSupport::Concern
  require 'concerns/crudable'
  include CRUDable

  def index
  end

  def create
    obj = resource.tap(&:save!)
    render json: obj, status: 201
  end

  def update
    resource.update!(resource_params)
    render nothing: true, status: 204
  end

  def destroy
    authorize! :destroy, resource
    resource.destroy
    render nothing: true, status: 204
  end

  def resource_params
    # params.require(model_sym_name).permit(:str, :other_str)
  end

end