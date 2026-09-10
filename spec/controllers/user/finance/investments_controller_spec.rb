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
    it 'renders index successfully and handles search filters' do
      get :index, params: { q: { name_cont: 'Bank' } }
      expect(response).to be_successful
    end
  end

  describe 'GET #show' do
    it 'renders show template' do
      get :show, params: { id: investment.id }
      expect(response).to be_successful
    end
  end

  describe 'GET #new' do
    it 'renders new template' do
      get :new
      expect(response).to be_successful
    end
  end

  describe 'GET #edit' do
    it 'renders edit template' do
      get :edit, params: { id: investment.id }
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

    it 'renders new with unprocessable_entity on invalid params' do
      post :create, params: { finance_investment: { name: '' } }
      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe 'PATCH #update' do
    it 'updates the investment asset' do
      patch :update, params: { id: investment.id, finance_investment: { name: 'Bank Central Asia Tbk' } }
      expect(response).to redirect_to(user_finance_investments_path)
      expect(investment.reload.name).to eq('Bank Central Asia Tbk')
    end

    it 'renders edit with unprocessable_entity on failure' do
      patch :update, params: { id: investment.id, finance_investment: { name: '' } }
      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe 'DELETE #destroy' do
    it 'destroys the investment and redirects' do
      expect do
        delete :destroy, params: { id: investment.id }
      end.to change(user.finance_investments, :count).by(-1)
      expect(response).to redirect_to(user_finance_investments_path)
    end
  end
end
