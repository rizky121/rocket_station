# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Finance::ReportAggregationService do
  let(:user) { create(:user) }

  describe '.period_bounds' do
    let(:date) { Date.new(2026, 8, 15) }

    it 'calculates monthly bounds correctly' do
      start_d, end_d, label = described_class.period_bounds('monthly', date)
      expect(start_d).to eq(date.beginning_of_month)
      expect(end_d).to eq(date.end_of_month)
      expect(label).to eq('August 2026')
    end

    it 'calculates daily bounds correctly' do
      start_d, end_d, label = described_class.period_bounds('daily', date)
      expect(start_d).to eq(date.beginning_of_day)
      expect(end_d).to eq(date.end_of_day)
      expect(label).to eq('15 August 2026')
    end

    it 'calculates weekly bounds correctly' do
      start_d, end_d, label = described_class.period_bounds('weekly', date)
      expect(start_d).to eq(date.beginning_of_week)
      expect(end_d).to eq(date.end_of_week)
      expect(label).to include('Week 33, 2026')
    end

    it 'calculates yearly bounds correctly' do
      start_d, end_d, label = described_class.period_bounds('yearly', date)
      expect(start_d).to eq(date.beginning_of_year)
      expect(end_d).to eq(date.end_of_year)
      expect(label).to eq('Year 2026')
    end
  end

  describe '.balance_sheet_snapshot and .period_financials' do
    let(:account) { create(:finance_account, user: user) }

    it 'computes balance sheet and period financials' do
      create(:finance_saving_contribution,
             saving: create(:finance_saving, user: user, account: account),
             amount_cents: 500_000_00)

      create(:finance_investment,
             user: user,
             status: :active,
             initial_amount_cents: 1_000_000_00,
             current_value_cents: 1_200_000_00)

      create(:finance_loan,
             user: user,
             loan_direction: :received,
             status: :active,
             principal_amount_cents: 2_000_000_00,
             total_paid_cents: 500_000_00)

      create(:finance_loan,
             user: user,
             loan_direction: :given,
             status: :active,
             principal_amount_cents: 1_000_000_00,
             total_paid_cents: 0)

      snapshot = described_class.balance_sheet_snapshot(user)
      expect(snapshot[:total_savings_contributed].cents).to eq(500_000_00)
      expect(snapshot[:total_investment_valuation].cents).to eq(1_200_000_00)
      expect(snapshot[:investment_return_cents]).to eq(200_000_00)
      expect(snapshot[:investment_return_pct]).to eq(20.0)
      expect(snapshot[:total_debt_outstanding].cents).to eq(1_500_000_00)
      expect(snapshot[:total_receivables_outstanding].cents).to eq(1_000_000_00)

      create(:finance_record, :income, user: user, account: account, amount_cents: 5_000_000_00,
                                       income_category: :salary)
      create(:finance_record, :expense, user: user, account: account, amount_cents: 2_000_000_00,
                                        expense_category: :food_beverage)

      financials = described_class.period_financials(user.finance_records)
      expect(financials[:total_income].cents).to eq(5_000_000_00)
      expect(financials[:total_expense].cents).to eq(2_000_000_00)
      expect(financials[:net_balance].cents).to eq(3_000_000_00)
      expect(financials[:savings_rate]).to eq(60.0)
    end
  end

  describe '.budget_compliance' do
    let(:account) { create(:finance_account, user: user) }

    it 'counts on-track vs over-budget envelopes' do
      user.finance_plannings.create!(
        name: 'Groceries',
        record_type: :expense,
        expense_category: :food_beverage,
        planned_amount_cents: 1_000_000_00,
        starts_at: Date.current.beginning_of_month,
        ends_at: Date.current.end_of_month,
        status: :active
      )
      res = described_class.budget_compliance(user)
      expect(res[:on_track]).to eq(1)
      expect(res[:over_budget]).to eq(0)

      # Create expense exceeding planned amount
      user.finance_records.create!(
        account: account,
        record_type: :expense,
        expense_category: :food_beverage,
        amount_cents: 1_500_000_00,
        recorded_at: Date.current
      )

      res2 = described_class.budget_compliance(user)
      expect(res2[:over_budget]).to eq(1)
    end
  end
end
