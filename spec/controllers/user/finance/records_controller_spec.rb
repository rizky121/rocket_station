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

    it 'filters by category and account_id' do
      get :index, params: { category: 'food_beverage', account_id: account.id, record_type: 'expense' }
      expect(response).to be_successful

      get :index, params: { category: 'salary', account_id: account.id, record_type: 'income' }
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

      it 'creates a record successfully and respects return_to' do
        expect do
          post :create, params: valid_params.merge(return_to: user_finance_accounts_path)
        end.to change(user.finance_records, :count).by(1)
        expect(response).to redirect_to(user_finance_accounts_path)
      end

      it 'handles invalid date gracefully falling back to Time.current' do
        post :create, params: {
          finance_record: {
            account_id: account.id,
            record_type: 'expense',
            expense_category: 'food_beverage',
            amount: '10000',
            recorded_at: 'not-a-date'
          }
        }
        expect(response).to redirect_to(user_finance_records_path)
      end

      it 'renders new with unprocessable_entity on standard creation failure' do
        post :create, params: { finance_record: { amount: '' } }
        expect(response).to have_http_status(:unprocessable_entity)
      end

      it 'redirects with alert when modal creation fails' do
        request.env['HTTP_REFERER'] = user_finance_records_path
        post :create, params: { from_modal: 'true', finance_record: { amount: '' } }
        expect(response).to redirect_to(user_finance_records_path)
        expect(flash[:alert]).to be_present
      end

      it 'redirects to referer on successful modal creation' do
        request.env['HTTP_REFERER'] = user_finance_root_path
        post :create, params: valid_params.merge(from_modal: 'true')
        expect(response).to redirect_to(user_finance_root_path)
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

      it 'renders new with unprocessable_entity on batch failure' do
        invalid_batch = {
          finance_record: {
            account_id: account.id,
            record_type: 'expense',
            expense_category: 'transportation',
            amount: '',
            recorded_at: '2026-08-01, 2026-08-02'
          }
        }
        post :create, params: invalid_batch
        expect(response).to have_http_status(:unprocessable_entity)
      end
    end
  end

  describe 'PATCH #update' do
    it 'updates record attributes' do
      patch :update, params: { id: record.id, finance_record: { description: 'Updated Lunch' } }
      expect(response).to redirect_to(user_finance_records_path)
      expect(record.reload.description).to eq('Updated Lunch')
    end

    it 'renders edit with unprocessable_entity on update failure' do
      patch :update, params: { id: record.id, finance_record: { amount: '' } }
      expect(response).to have_http_status(:unprocessable_entity)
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

    it 'alerts when no records are selected' do
      post :bulk_destroy, params: { ids: [] }
      expect(response).to redirect_to(user_finance_records_path)
      expect(flash[:alert]).to include('No records were selected')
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

    it 'exports default records when ids are omitted' do
      post :bulk_export
      expect(response).to be_successful
      expect(response.header['Content-Type']).to include('text/csv')
    end
  end
end
