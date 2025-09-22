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
      render json: obj, status: :created
    else
      head :internal_server_error
    end
  end

  def update
    authorize! :update, resource
    if resource.valid?
      resource.update!(resource_params)
      head :no_content
    else
      head :internal_server_error
    end
  end

  def destroy
    authorize! :destroy, resource
    resource.destroy
    head :no_content
  end

  def resource_params
  end
end
