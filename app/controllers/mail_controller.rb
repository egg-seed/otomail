class MailController < ApplicationController
  before_action :authentication!
  def forward
    @author = Author.new
  end
end
