require 'rails_helper'

RSpec.describe SessionController, type: :controller do
  describe 'GET #login' do
    it 'returns http success' do
      get :login
      expect(response).to have_http_status(:success)
    end
  end

  describe 'GET #logout' do
    it 'redirects to the login page' do
      get :logout
      expect(response).to redirect_to(root_url)
    end
  end
end
