# frozen_string_literal: true

require 'rails_helper'

RSpec.describe User::Finance::RecordsController, type: :controller do
  let(:user) { create(:user, :confirmed) }
  let(:account) do
    user.finance_accounts.create!(
      name: 'Main Wallet',
      account_type: :cash,
      currency: 'IDR',
      initial_balance_cents: 1_000_000_00,
      status: :active
    )
  end
  let!(:record) do
    user.finance_records.create!(
      account: account,
      record_type: :expense,
      expense_category: :food_beverage,
      amount: Money.new(45_000_00, 'IDR'),
      recorded_at: Time.current,
      description: 'Lunch'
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

    it 'exports CSV format' do
      get :index, format: :csv
      expect(response).to be_successful
      expect(response.header['Content-Type']).to include('text/csv')
    end
  end

  describe 'GET #show' do
    it 'renders show template' do
      get :show, params: { id: record.id }
      expect(response).to be_successful
    end
  end

  describe 'GET #new' do
    it 'renders new template' do
      get :new
      expect(response).to be_successful
    end
  end

  describe 'GET #quick_new' do
    it 'renders quick_new without layout' do
      get :quick_new, params: { type: 'income' }
      expect(response).to be_successful
    end
  end

  describe 'POST #create' do
    context 'single record creation' do
      let(:valid_params) do
        {
          finance_record: {
            account_id: account.id,
            record_type: 'income',
            income_category: 'salary',
            amount: '5000000',
            recorded_at: Date.current.to_s,
            description: 'Monthly Salary'
          }
        }
      end

      it 'creates a record successfully' do
        expect do
          post :create, params: valid_params
        end.to change(user.finance_records, :count).by(1)
        expect(response).to redirect_to(user_finance_records_path)
      end
    end

    context 'multi-date batch creation' do
      let(:batch_params) do
        {
          finance_record: {
            account_id: account.id,
            record_type: 'expense',
            expense_category: 'transportation',
            amount: '20000',
            recorded_at: '2026-08-01, 2026-08-02, 2026-08-03',
            description: 'Daily Train'
          }
        }
      end

      it 'creates multiple records across dates' do
        expect do
          post :create, params: batch_params
        end.to change(user.finance_records, :count).by(3)
        expect(response).to redirect_to(user_finance_records_path)
      end
    end
  end

  describe 'PATCH #update' do
    it 'updates record attributes' do
      patch :update, params: { id: record.id, finance_record: { description: 'Updated Lunch' } }
      expect(response).to redirect_to(user_finance_records_path)
      expect(record.reload.description).to eq('Updated Lunch')
    end
  end

  describe 'DELETE #destroy' do
    it 'deletes the record' do
      expect do
        delete :destroy, params: { id: record.id }
      end.to change(user.finance_records, :count).by(-1)
      expect(response).to redirect_to(user_finance_records_path)
    end
  end

  describe 'POST #bulk_destroy' do
    it 'deletes selected records' do
      post :bulk_destroy, params: { ids: [record.id] }
      expect(response).to redirect_to(user_finance_records_path)
      expect(Finance::Record.where(id: record.id)).not_to exist
    end
  end

  describe 'POST #bulk_export' do
    it 'exports selected records as CSV with csv format' do
      post :bulk_export, params: { ids: [record.id] }, format: :csv
      expect(response).to be_successful
      expect(response.header['Content-Type']).to include('text/csv')
    end

    it 'exports selected records as CSV with default html format' do
      post :bulk_export, params: { ids: [record.id] }
      expect(response).to be_successful
      expect(response.header['Content-Type']).to include('text/csv')
    end
  end
end
