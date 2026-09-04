# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Finance::DashboardAggregationService do
  let(:user) { create(:user) }
  let(:account) { user.finance_accounts.create!(name: 'BCA', account_type: :bank, currency: 'IDR') }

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
  end

  describe '.call' do
    it 'aggregates income, expenses, and category metrics correctly' do
      result = described_class.call(user: user, selected_month: Date.current.beginning_of_month)

      expect(result[:total_income]).to eq(Money.new(10_000_000_00, 'IDR'))
      expect(result[:total_expense]).to eq(Money.new(2_000_000_00, 'IDR'))
      expect(result[:net_balance]).to eq(Money.new(8_000_000_00, 'IDR'))
      expect(result[:expense_ratio]).to eq(20)
      expect(result[:income_by_category].first[:key]).to eq('salary')
      expect(result[:expense_by_category].first[:key]).to eq('food_beverage')
    end
  end
end
