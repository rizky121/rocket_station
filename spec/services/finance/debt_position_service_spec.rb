# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Finance::DebtPositionService do
  let(:user) { create(:user) }

  before do
    user.finance_loans.create!(
      counterparty_name: 'Bank Mandiri',
      loan_direction: :received,
      principal_amount_cents: 100_000_000_00,
      total_paid_cents: 20_000_000_00,
      disbursed_at: Date.current,
      status: :active
    )
    user.finance_loans.create!(
      counterparty_name: 'Bob',
      loan_direction: :given,
      principal_amount_cents: 30_000_000_00,
      total_paid_cents: 10_000_000_00,
      disbursed_at: Date.current,
      status: :active
    )
  end

  describe '.call' do
    it 'calculates borrowed outstanding, lent outstanding, and net debt position' do
      res = described_class.call(user.finance_loans.active)
      expect(res[:total_borrowed_outstanding]).to eq(Money.new(80_000_000_00))
      expect(res[:total_lent_outstanding]).to eq(Money.new(20_000_000_00))
      expect(res[:net_debt_position]).to eq(Money.new(-60_000_000_00))
    end
  end
end
