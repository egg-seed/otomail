class ApplicationController < ActionController::Base
  before_action :authentication!
  # Prevent CSRF attacks by raising an exception.
  # For APIs, you may want to use :null_session instead.
  protect_from_forgery with: :exception

  rescue_from CanCan::AccessDenied do |exception|
    redirect_to root_url, :alert => exception.message
  end

  def current_user
    if session.include?(:current_user)
      User.find_by(id: session[:current_user]['id'])
    end
  end

  private

  def authentication!
    unless session.include?(:current_user)
      redirect_to :root
    end
  end
end
