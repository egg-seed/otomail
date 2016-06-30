require 'crudable'
module Api
  extend ActiveSupport::Concern
  include ::CRUDable

  def index
  end

  def show
  end

  def create
    authorize! :create, resource
    obj = resource.tap(&:save!)
    render json: obj, status: 201
  end

  def update
    authorize! :update, resource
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