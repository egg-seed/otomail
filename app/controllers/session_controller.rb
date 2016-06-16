class SessionController < ApplicationController
  skip_before_action :authentication!
  def login
    p session

    valid = false
    if params.include?(:form_login)
      @form_login = Form::Login.new(resource_params)
      valid = @form_login.valid?
    else
      @form_login = Form::Login.new()
    end

    if valid
      user = User.find_by(name: params[:form_login][:name])
      session[:current_user] = user
      # 管理者情報をsessionに保存
      redirect_to :mail_forward
    end

  end

  def logout
    reset_session
    # ログイン画面へ
    redirect_to root_url
  end

  private

  def resource_params
      params.require(:form_login).permit(:name, :password)
  end

end
