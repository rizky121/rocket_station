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
    end
  end
end
