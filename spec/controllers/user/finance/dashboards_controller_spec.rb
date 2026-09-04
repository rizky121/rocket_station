# frozen_string_literal: true

require 'rails_helper'

RSpec.describe User::Finance::DashboardsController, type: :controller do
  let(:user) { create(:user, :confirmed) }

  before do
    sign_in user
  end

  describe 'GET #index' do
    it 'renders the index template with successful response' do
      get :index
      expect(response).to be_successful
    end

    it 'handles specific month param' do
      get :index, params: { month: '2026-01' }
      expect(response).to be_successful
    end
  end

  describe 'POST #toggle_masking' do
    it 'toggles masking session variable' do
      post :toggle_masking, format: :json
      expect(response).to be_successful
      json = JSON.parse(response.body)
      expect(json['masked']).to be true
    end
  end
end
