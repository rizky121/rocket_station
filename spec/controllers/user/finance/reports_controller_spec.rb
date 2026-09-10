# frozen_string_literal: true

require 'rails_helper'

RSpec.describe User::Finance::ReportsController, type: :controller do
  let(:user) { create(:user, :confirmed) }
  let(:account) do
    user.finance_accounts.create!(
      name: 'Main Bank',
      account_type: :bank,
      currency: 'IDR',
      status: :active
    )
  end

  before do
    user.finance_records.create!(
      account: account,
      record_type: :income,
      income_category: :salary,
      amount: Money.new(10_000_000_00, 'IDR'),
      recorded_at: Date.current
    )
    user.finance_records.create!(
      account: account,
      record_type: :expense,
      expense_category: :food_beverage,
      amount: Money.new(2_000_000_00, 'IDR'),
      recorded_at: Date.current
    )
    sign_in user
  end

  describe 'GET #index' do
    it 'renders report analytics' do
      get :index, params: { period: 'monthly' }
      expect(response).to be_successful
    end

    it 'handles default params and invalid date param gracefully' do
      get :index
      expect(response).to be_successful

      get :index, params: { date: 'invalid-date' }
      expect(response).to be_successful
    end

    it 'exports report as CSV' do
      get :index, params: { period: 'monthly' }, format: :csv
      expect(response).to be_successful
      expect(response.header['Content-Type']).to include('text/csv')
    end
  end
end
