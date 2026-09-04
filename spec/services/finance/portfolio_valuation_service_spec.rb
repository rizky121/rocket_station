# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Finance::PortfolioValuationService do
  let(:user) { create(:user) }

  before do
    user.finance_investments.create!(
      name: 'BBCA',
      investment_type: :stock,
      initial_amount_cents: 10_000_000_00,
      current_value_cents: 12_000_000_00,
      started_at: Date.current,
      status: :active
    )
  end

  describe '.call' do
    it 'calculates portfolio valuation, return percentage, and alpha' do
      res = described_class.call(user.finance_investments.active)
      expect(res[:total_invested]).to eq(Money.new(10_000_000_00))
      expect(res[:total_current_value]).to eq(Money.new(12_000_000_00))
      expect(res[:total_gain_loss]).to eq(Money.new(2_000_000_00))
      expect(res[:total_gain_loss_percentage]).to eq(20.0)
      expect(res[:is_portfolio_gain]).to be true
      expect(res[:alpha_pct]).to eq(13.2)
    end
  end
end
