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
    if resource.valid?
      obj = resource.tap(&:save!)
      render json: obj, status: 201
    else
      p resource.errors
      render nothing: true, status: 500
    end
  end

  def update
    authorize! :update, resource
    if resource.valid?
      resource.update!(resource_params)
      render nothing: true, status: 204
    else
      render nothing: true, status: 500
    end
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