# frozen_string_literal: true

require 'rails_helper'

RSpec.describe User::Finance::SavingsController, type: :controller do
  let(:user) { create(:user, :confirmed) }
  let(:account) do
    user.finance_accounts.create!(
      name: 'Savings Acc',
      account_type: :bank,
      currency: 'IDR',
      status: :active
    )
  end
  let!(:saving) do
    user.finance_savings.create!(
      name: 'Japan Vacation',
      account: account,
      target_amount_cents: 30_000_000_00,
      current_amount_cents: 10_000_000_00,
      target_date: 1.year.from_now,
      status: :active
    )
  end

  before do
    sign_in user
  end

  describe 'GET #index' do
    it 'renders index with success' do
      get :index
      expect(response).to be_successful
    end
  end

  describe 'GET #show' do
    it 'renders show template' do
      get :show, params: { id: saving.id }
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
      get :edit, params: { id: saving.id }
      expect(response).to be_successful
    end
  end

  describe 'POST #create' do
    it 'creates a saving goal and redirects' do
      params = {
        finance_saving: {
          name: 'New Laptop',
          account_id: account.id,
          target_amount: '20000000',
          target_date: 6.months.from_now,
          status: 'active'
        }
      }
      expect do
        post :create, params: params
      end.to change(user.finance_savings, :count).by(1)
      expect(response).to redirect_to(user_finance_savings_path)
    end

    it 'renders new with unprocessable_entity on failure' do
      post :create, params: { finance_saving: { name: '' } }
      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe 'PATCH #update' do
    it 'updates saving goal and redirects' do
      patch :update, params: { id: saving.id, finance_saving: { name: 'Kyoto Vacation' } }
      expect(response).to redirect_to(user_finance_savings_path)
      expect(saving.reload.name).to eq('Kyoto Vacation')
    end

    it 'renders edit with unprocessable_entity on invalid params' do
      patch :update, params: { id: saving.id, finance_saving: { name: '' } }
      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe 'DELETE #destroy' do
    it 'destroys saving goal and redirects' do
      expect do
        delete :destroy, params: { id: saving.id }
      end.to change(user.finance_savings, :count).by(-1)
      expect(response).to redirect_to(user_finance_savings_path)
    end
  end

  describe 'POST #pause, #resume, #complete' do
    it 'pauses, resumes, and completes the saving goal' do
      post :pause, params: { id: saving.id }
      expect(response).to redirect_to(user_finance_saving_path(saving))
      expect(saving.reload.status).to eq('paused')

      post :resume, params: { id: saving.id }
      expect(response).to redirect_to(user_finance_saving_path(saving))
      expect(saving.reload.status).to eq('active')

      post :complete, params: { id: saving.id }
      expect(response).to redirect_to(user_finance_saving_path(saving))
      expect(saving.reload.status).to eq('completed')
    end
  end
end
