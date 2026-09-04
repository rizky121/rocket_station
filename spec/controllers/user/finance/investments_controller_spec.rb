# frozen_string_literal: true

require 'rails_helper'

RSpec.describe User::Finance::InvestmentsController, type: :controller do
  let(:user) { create(:user, :confirmed) }
  let!(:investment) do
    user.finance_investments.create!(
      name: 'Bank Central Asia',
      investment_type: :stock,
      initial_amount_cents: 10_000_000_00,
      current_value_cents: 12_000_000_00,
      started_at: Date.current,
      status: :active
    )
  end

  before do
    sign_in user
  end

  describe 'GET #index' do
    it 'renders index successfully' do
      get :index
      expect(response).to be_successful
    end
  end

  describe 'GET #show' do
    it 'renders show template' do
      get :show, params: { id: investment.id }
      expect(response).to be_successful
    end
  end

  describe 'POST #create' do
    it 'creates an investment asset' do
      params = {
        finance_investment: {
          name: 'S&P 500 ETF',
          investment_type: 'mutual_fund',
          initial_amount: '5000000',
          current_value: '5000000',
          started_at: Date.current,
          status: 'active'
        }
      }
      expect do
        post :create, params: params
      end.to change(user.finance_investments, :count).by(1)
      expect(response).to redirect_to(user_finance_investments_path)
    end
  end
end
