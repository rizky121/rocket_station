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

    it 'includes planning compliance and upcoming reminders' do
      create(:finance_planning,
             user: user,
             status: :active,
             expense_category: :food_beverage,
             planned_amount: Money.new(1_500_000_00, 'IDR'),
             starts_at: Date.current.beginning_of_month,
             ends_at: Date.current.end_of_month)

      create(:finance_insurance,
             user: user,
             status: :active,
             name: 'Life Guard',
             provider: 'Prudential',
             next_payment_at: 3.days.from_now.to_date)

      create(:finance_loan,
             user: user,
             status: :active,
             counterparty_name: 'John Doe',
             loan_direction: :given,
             due_at: 5.days.from_now.to_date)

      create(:finance_tax,
             user: user,
             status: :draft,
             tax_year: 2026,
             tax_type: :income_tax,
             due_at: 7.days.from_now.to_date)

      result = described_class.call(user: user, selected_month: Date.current.beginning_of_month)

      expect(result[:planning_compliance].first[:over_budget]).to be true
      expect(result[:upcoming_reminders].size).to eq(3)
      expect(result[:upcoming_reminders].map do |r|
               r[:subtitle]
             end).to include('Insurance Premium', 'Loan Installment', 'Tax Filing Due')
    end
  end
end
