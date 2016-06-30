class MediaScaffoldController < ApplicationController
  include ::CRUDable
  skip_before_action :set_resource

  def index
    @media_scaffold = params.include?(model_sym_name)? MediaScaffold.new(resource_params):MediaScaffold.new()
    authorize! :create, resource
  end



  def edit
    @media_scaffold = params.include?(model_sym_name)? MediaScaffold.new(resource_params):MediaScaffold.new()
    authorize! :update, @media_scaffold
  end

  def resource_params
    params.require(model_sym_name).permit(:name, :icon, :time_span, :max_characters, :email, :enable)
  end
end
