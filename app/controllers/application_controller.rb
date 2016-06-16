class ApplicationController < ActionController::Base
  before_action :authentication!
  # Prevent CSRF attacks by raising an exception.
  # For APIs, you may want to use :null_session instead.
  protect_from_forgery with: :exception

  private

  def authentication!
    unless session.include?(:current_user)
      redirect_to :root
    end
  end
end
