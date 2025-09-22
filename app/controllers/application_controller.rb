class ApplicationController < ActionController::Base
  before_action :authenticate!

  protect_from_forgery with: :exception

  helper_method :current_user

  rescue_from CanCan::AccessDenied do |exception|
    redirect_to root_url, alert: exception.message
  end

  private

  def current_user
    return @current_user if defined?(@current_user)

    @current_user = User.find_by(id: session[:current_user_id]) if session[:current_user_id].present?
  end

  def authenticate!
    redirect_to root_path unless current_user
  end
end
