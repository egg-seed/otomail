class Api::MediaScaffoldsController < ApplicationController
  require 'concerns/api'
  include Api

  def resource_params
    params.require(model_sym_name).permit(:name, :icon, :time_span, :max_characters, :email, :enable)
  end

end
