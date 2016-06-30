class MailController < ApplicationController
  before_action :set_resource
  def forward

  end

  def new
    authorize! :create, resource
  end

  def edit
    authorize! :update, resource
  end

  private

  def resource
    @author
  end

  def set_resource
    @author = Author.new
  end

  def resource_params
    params.require(:author).permit(:name, :kana, :email, :email_enable, :spoofed_email, :forward_email, :private_id)
  end

end
