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

  describe 'GET #new' do
    it 'renders new template' do
      get :new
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
  end

  describe 'POST #generate_now' do
    it 'generates a new record from the template' do
      expect do
        post :generate_now, params: { id: template.id }
      end.to change(user.finance_records, :count).by(1)
      expect(response).to redirect_to(user_finance_records_path)
    end
  end
end
