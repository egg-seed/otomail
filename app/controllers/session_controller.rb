class SessionController < ApplicationController
  skip_before_action :authenticate!

  def login
    @form_login = Form::Login.new(login_params)

    if params.key?(:form_login) && @form_login.valid?
      if (user = User.find_by(name: @form_login.name))
        session[:current_user_id] = user.id
        redirect_to mail_forward_path and return
      end
    end
  end

  def logout
    reset_session
    redirect_to root_url
  end

  private

  def login_params
    params.fetch(:form_login, {}).permit(:name, :password)
  end
end
