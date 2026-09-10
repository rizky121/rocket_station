# frozen_string_literal: true

require 'rails_helper'

RSpec.describe User::Finance::AccountsController, type: :controller do
  let(:user) { create(:user, :confirmed) }
  let!(:account) do
    user.finance_accounts.create!(
      name: 'Primary Bank',
      account_type: :bank,
      currency: 'IDR',
      initial_balance_cents: 10_000_000_00,
      status: :active
    )
  end

  before do
    sign_in user
  end

  describe 'GET #index' do
    it 'renders the index template with successful response' do
      get :index
      expect(response).to be_successful
    end
  end

  describe 'GET #show' do
    it 'renders the show template' do
      get :show, params: { id: account.id }
      expect(response).to be_successful
    end
  end

  describe 'GET #new' do
    it 'renders new template' do
      get :new
      expect(response).to be_successful
    end
  end

  describe 'POST #create' do
    context 'with valid attributes' do
      let(:valid_params) do
        {
          finance_account: {
            name: 'Emergency Savings',
            account_type: 'bank',
            currency: 'IDR',
            status: 'active'
          }
        }
      end

      it 'creates a new account and redirects' do
        expect do
          post :create, params: valid_params
        end.to change(user.finance_accounts, :count).by(1)
        expect(response).to redirect_to(user_finance_accounts_path)
      end
    end

    context 'with invalid attributes' do
      it 'renders new with unprocessable_entity' do
        post :create, params: { finance_account: { name: '' } }
        expect(response).to have_http_status(:unprocessable_entity)
      end
    end
  end

  describe 'PATCH #update' do
    it 'updates account attributes and redirects' do
      patch :update, params: { id: account.id, finance_account: { name: 'Updated Bank' } }
      expect(response).to redirect_to(user_finance_accounts_path)
      expect(account.reload.name).to eq('Updated Bank')
    end

    it 'renders edit with unprocessable_entity when attributes are invalid' do
      patch :update, params: { id: account.id, finance_account: { name: '' } }
      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe 'DELETE #destroy' do
    it 'deletes an account with no transactions' do
      expect do
        delete :destroy, params: { id: account.id }
      end.to change(user.finance_accounts, :count).by(-1)
      expect(response).to redirect_to(user_finance_accounts_path)
    end

    it 'prevents deleting an account with existing records' do
      user.finance_records.create!(
        account: account,
        record_type: :expense,
        expense_category: :food_beverage,
        amount: Money.new(50_000_00, 'IDR'),
        recorded_at: Date.current
      )

      expect do
        delete :destroy, params: { id: account.id }
      end.not_to change(user.finance_accounts, :count)
      expect(response).to redirect_to(user_finance_accounts_path)
      expect(flash[:alert]).to be_present
    end
  end

  describe 'POST #set_default' do
    it 'sets the account as default' do
      post :set_default, params: { id: account.id }
      expect(response).to redirect_to(user_finance_accounts_path)
      expect(account.reload.is_default).to be true
    end
  end
end
