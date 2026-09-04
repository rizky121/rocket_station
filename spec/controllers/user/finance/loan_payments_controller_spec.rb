# frozen_string_literal: true

require 'rails_helper'

RSpec.describe User::Finance::LoanPaymentsController, type: :controller do
  let(:user) { create(:user, :confirmed) }
  let(:loan) do
    user.finance_loans.create!(
      counterparty_name: 'Bank BCA',
      loan_direction: :received,
      principal_amount_cents: 20_000_000_00,
      total_paid_cents: 0,
      disbursed_at: Date.current,
      status: :active
    )
  end

  before do
    sign_in user
  end

  describe 'POST #create' do
    it 'creates a loan payment and updates loan total_paid' do
      params = {
        loan_id: loan.id,
        finance_loan_payment: {
          amount: '2000000',
          paid_at: Date.current,
          payment_type: 'combined'
        }
      }
      expect do
        post :create, params: params
      end.to change(loan.loan_payments, :count).by(1)
      expect(response).to redirect_to(user_finance_loan_path(loan))
    end
  end
end
