# frozen_string_literal: true

require 'rails_helper'

RSpec.describe User::Finance::LoansController, type: :controller do
  let(:user) { create(:user, :confirmed) }
  let!(:loan) do
    user.finance_loans.create!(
      counterparty_name: 'Bank Mandiri',
      loan_direction: :received,
      principal_amount_cents: 50_000_000_00,
      total_paid_cents: 10_000_000_00,
      disbursed_at: Date.current,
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
      get :show, params: { id: loan.id }
      expect(response).to be_successful
    end
  end

  describe 'POST #create' do
    it 'creates a loan record' do
      params = {
        finance_loan: {
          counterparty_name: 'John Doe',
          loan_direction: 'given',
          principal_amount: '5000000',
          disbursed_at: Date.current,
          status: 'active'
        }
      }
      expect do
        post :create, params: params
      end.to change(user.finance_loans, :count).by(1)
      expect(response).to redirect_to(user_finance_loans_path)
    end
  end
end
