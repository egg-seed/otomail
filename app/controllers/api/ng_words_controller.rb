class Api::NgWordsController < ApplicationController
  require 'concerns/api'
  include Api

  def resource_params
    params.require(model_sym_name).permit(:str, :other_str)
  end

end
