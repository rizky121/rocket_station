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
    it 'renders index successfully and handles search filters' do
      get :index, params: { q: { counterparty_name_cont: 'Mandiri' } }
      expect(response).to be_successful
    end
  end

  describe 'GET #show' do
    it 'renders show template' do
      get :show, params: { id: loan.id }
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
      get :edit, params: { id: loan.id }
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

    it 'renders new with unprocessable_entity on invalid params' do
      post :create, params: { finance_loan: { principal_amount: '' } }
      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe 'PATCH #update' do
    it 'updates the loan record' do
      patch :update, params: { id: loan.id, finance_loan: { counterparty_name: 'Bank Mandiri Syariah' } }
      expect(response).to redirect_to(user_finance_loans_path)
      expect(loan.reload.counterparty_name).to eq('Bank Mandiri Syariah')
    end

    it 'renders edit with unprocessable_entity on failure' do
      patch :update, params: { id: loan.id, finance_loan: { principal_amount: '' } }
      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe 'DELETE #destroy' do
    it 'destroys the loan and redirects' do
      expect do
        delete :destroy, params: { id: loan.id }
      end.to change(user.finance_loans, :count).by(-1)
      expect(response).to redirect_to(user_finance_loans_path)
    end
  end
end
