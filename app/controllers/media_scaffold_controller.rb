class MediaScaffoldController < ApplicationController
  require 'concerns/crudable'
  include CRUDable

  def index
    @media_scaffold = params.include?(model_sym_name)? MediaScaffold.new(resource_params):MediaScaffold.new()
  end

  def resource_params
    params.require(model_sym_name).permit(:name, :icon, :time_span, :max_characters, :email, :enable)
  end
end
