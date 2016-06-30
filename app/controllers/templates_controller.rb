class TemplatesController < ApplicationController
  def generate
    render template: "#{params[:controller_name]}/#{params[:action_name]}", layout: false
  end
end
