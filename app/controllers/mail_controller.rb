class MailController < ApplicationController
  def forward
    @author = Author.new
  end
end
