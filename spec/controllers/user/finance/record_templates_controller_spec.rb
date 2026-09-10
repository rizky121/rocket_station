# frozen_string_literal: true

require 'rails_helper'

RSpec.describe User::Finance::RecordTemplatesController, type: :controller do
  let(:user) { create(:user, :confirmed) }
  let(:account) { user.finance_accounts.create!(name: 'BCA', account_type: :bank, currency: 'IDR', status: :active) }
  let!(:template) do
    user.finance_record_templates.create!(
      name: 'Internet Bill',
      account: account,
      record_type: :expense,
      expense_category: :utilities,
      amount: Money.new(450_000_00, 'IDR'),
      recurring: true,
      recurrence_type: :monthly,
      recurrence_day: 5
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
    it 'redirects to edit template' do
      get :show, params: { id: template.id }
      expect(response).to redirect_to(edit_user_finance_record_template_path(template))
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
      get :edit, params: { id: template.id }
      expect(response).to be_successful
    end
  end

  describe 'POST #create' do
    it 'creates a template and redirects' do
      params = {
        finance_record_template: {
          name: 'Electricity',
          account_id: account.id,
          record_type: 'expense',
          expense_category: 'utilities',
          amount: '300000',
          recurring: true,
          recurrence_type: 'monthly',
          recurrence_day: 10
        }
      }
      expect do
        post :create, params: params
      end.to change(user.finance_record_templates, :count).by(1)
      expect(response).to redirect_to(user_finance_record_templates_path)
    end

    it 'renders new with unprocessable_entity on invalid params' do
      post :create, params: { finance_record_template: { name: '' } }
      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe 'PATCH #update' do
    it 'updates template and redirects' do
      patch :update, params: { id: template.id, finance_record_template: { name: 'Home Fiber' } }
      expect(response).to redirect_to(user_finance_record_templates_path)
      expect(template.reload.name).to eq('Home Fiber')
    end

    it 'renders edit with unprocessable_entity on failure' do
      patch :update, params: { id: template.id, finance_record_template: { name: '' } }
      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe 'DELETE #destroy' do
    it 'destroys template and redirects' do
      expect do
        delete :destroy, params: { id: template.id }
      end.to change(user.finance_record_templates, :count).by(-1)
      expect(response).to redirect_to(user_finance_record_templates_path)
    end
  end

  describe 'POST #starter_kit' do
    it 'generates starter kit and redirects' do
      post :starter_kit
      expect(response).to redirect_to(user_finance_record_templates_path)
      expect(flash[:notice]).to include('Starter recurring templates generated')
    end
  end

  describe 'POST #generate_now' do
    it 'generates a new record from the template' do
      expect do
        post :generate_now, params: { id: template.id }
      end.to change(user.finance_records, :count).by(1)
      expect(response).to redirect_to(user_finance_records_path)
    end

    it 'redirects with alert if record cannot be saved' do
      template.update_column(:amount_cents, nil) # invalid record amount
      allow_any_instance_of(Finance::Record).to receive(:save).and_return(false)
      post :generate_now, params: { id: template.id }
      expect(response).to redirect_to(user_finance_record_templates_path)
      expect(flash[:alert]).to include('Could not generate transaction')
    end
  end
end
