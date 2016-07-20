class MailController < ApplicationController
  before_action :set_resource, except: %w(csv_download)
  def forward

  end

  def csv_download
    authorize! :destroy, resource
    @authors = Author.eager_load({'media' => 'media_scaffold'}).order(:id).order('media_scaffolds.id')
    # .merge(MediaScaffold.enabled)
    #.merge(Medium.enabled)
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
