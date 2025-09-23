class UserController < ApplicationController
  include ::Crudable

  def index
    @user = params.include?(model_sym_name)? User.new(resource_params):User.new()
  end

  def resource_params
    params.require(model_sym_name).permit(:name, :email, :role, :password)
  end
end
