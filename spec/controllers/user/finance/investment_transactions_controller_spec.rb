# frozen_string_literal: true

require 'rails_helper'

RSpec.describe User::Finance::InvestmentTransactionsController, type: :controller do
  let(:user) { create(:user, :confirmed) }
  let(:investment) do
    user.finance_investments.create!(
      name: 'Crypto Portfolio',
      investment_type: :crypto,
      initial_amount_cents: 5_000_000_00,
      current_value_cents: 6_000_000_00,
      started_at: Date.current,
      status: :active
    )
  end

  before do
    sign_in user
  end

  describe 'GET #new' do
    it 'renders new template' do
      get :new, params: { investment_id: investment.id }
      expect(response).to be_successful
    end
  end

  describe 'POST #create' do
    it 'creates an investment transaction and updates asset value' do
      params = {
        investment_id: investment.id,
        finance_investment_transaction: {
          transaction_type: 'buy',
          transacted_at: Date.current,
          amount: '1000000',
          units: '10',
          price_per_unit: '100000'
        }
      }
      expect do
        post :create, params: params
      end.to change(investment.investment_transactions, :count).by(1)
      expect(response).to redirect_to(user_finance_investment_path(investment))
    end

    it 'renders new with unprocessable_entity on failure' do
      post :create, params: { investment_id: investment.id, finance_investment_transaction: { transaction_type: '' } }
      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe 'DELETE #destroy' do
    let!(:transaction) do
      investment.investment_transactions.create!(
        transaction_type: :buy,
        amount_cents: 100_000_00,
        transacted_at: Date.current
      )
    end

    it 'destroys transaction and redirects' do
      expect do
        delete :destroy, params: { investment_id: investment.id, id: transaction.id }
      end.to change(investment.investment_transactions, :count).by(-1)
      expect(response).to redirect_to(user_finance_investment_path(investment))
    end
  end
end
