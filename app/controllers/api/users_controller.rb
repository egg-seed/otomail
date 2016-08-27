class Api::UsersController < ApplicationController
  include ::Api
  def resource_params
    params.require(model_sym_name).permit(:name, :email, :role, :password)
  end
end
