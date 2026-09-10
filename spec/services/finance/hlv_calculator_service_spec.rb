# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Finance::HlvCalculatorService do
  let(:user) { create(:user) }

  before do
    user.finance_insurances.create!(
      name: 'Life Protection',
      provider: 'Prudential',
      insurance_type: :life,
      coverage_amount_cents: 1_200_000_000_00,
      premium_amount_cents: 1_000_000_00,
      premium_period: :monthly,
      starts_at: Date.current,
      status: :active
    )
  end

  describe '.call' do
    it 'calculates total coverage, annual premium, and coverage adequacy' do
      res = described_class.call(user: user, active_insurances: user.finance_insurances.active)
      expect(res[:total_coverage]).to eq(Money.new(1_200_000_000_00))
      expect(res[:total_annual_premium]).to eq(Money.new(12_000_000_00))
      expect(res[:coverage_multiple]).to eq(0.0)
    end

    it 'handles quarterly, semi-annual, and annual premium calculations and expense baselines' do
      user.finance_insurances.create!(
        name: 'Health Guard',
        provider: 'Allianz',
        insurance_type: :health,
        coverage_amount_cents: 500_000_000_00,
        premium_amount_cents: 2_000_000_00,
        premium_period: :quarterly,
        starts_at: Date.current,
        status: :active
      )
      user.finance_insurances.create!(
        name: 'Auto Protect',
        provider: 'AXA',
        insurance_type: :vehicle,
        coverage_amount_cents: 300_000_000_00,
        premium_amount_cents: 3_000_000_00,
        premium_period: :semi_annual,
        starts_at: Date.current,
        status: :active
      )
      user.finance_insurances.create!(
        name: 'Home Shield',
        provider: 'MSIG',
        insurance_type: :property,
        coverage_amount_cents: 100_000_000_00,
        premium_amount_cents: 1_000_000_00,
        premium_period: :annual,
        starts_at: Date.current,
        status: :active
      )

      account = user.finance_accounts.create!(name: 'Main Account', account_type: :bank)
      user.finance_records.create!(
        account: account,
        record_type: :expense,
        expense_category: :food_beverage,
        amount_cents: 50_000_000_00,
        recorded_at: 2.months.ago
      )

      res = described_class.call(user: user, active_insurances: user.finance_insurances.active)
      # 12M + (2M * 4 = 8M) + (3M * 2 = 6M) + (1M * 1 = 1M) = 27M
      expect(res[:total_annual_premium]).to eq(Money.new(27_000_000_00))
      expect(res[:coverage_multiple]).to be > 0
    end
  end
end
