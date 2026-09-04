# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Finance::ReportAggregationService do
  let(:user) { create(:user) }

  describe '.period_bounds' do
    it 'calculates monthly bounds correctly' do
      date = Date.new(2026, 8, 15)
      start_d, end_d, label = described_class.period_bounds('monthly', date)
      expect(start_d).to eq(date.beginning_of_month)
      expect(end_d).to eq(date.end_of_month)
      expect(label).to eq('August 2026')
    end
  end

  describe '.budget_compliance' do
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
    end
  end
end
