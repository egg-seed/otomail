class NgWordController < ApplicationController
  require 'concerns/crudable'
  include CRUDable

  def index
    @ng_word = params.include?(model_sym_name)? NgWord.new(resource_params):NgWord.new()
  end

  def resource_params
    params.require(model_sym_name).permit(:str, :other_str)
  end

end
