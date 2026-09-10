# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Finance::AccountSummaryService do
  let(:user) { create(:user) }
  let!(:bank_acc) do
    user.finance_accounts.create!(
      name: 'Bank',
      account_type: :bank,
      currency: 'IDR',
      initial_balance_cents: 5_000_000_00
    )
  end
  let!(:wallet_acc) do
    user.finance_accounts.create!(
      name: 'GoPay',
      account_type: :e_wallet,
      currency: 'IDR',
      initial_balance_cents: 500_000_00
    )
  end

  describe '.summary_balances' do
    it 'calculates net worth, liquid balances, and depository metrics' do
      res = described_class.summary_balances(user.finance_accounts)
      expect(res[:total_net_worth]).to eq(Money.new(5_500_000_00, 'IDR'))
      expect(res[:banking_balance]).to eq(Money.new(5_000_000_00, 'IDR'))
      expect(res[:ewallet_cash_balance]).to eq(Money.new(500_000_00, 'IDR'))
      expect(res[:liquid_balance]).to eq(Money.new(5_500_000_00, 'IDR'))
    end
  end

  describe '.burn_and_runway' do
    it 'calculates runway months correctly' do
      user.finance_records.create!(
        account: bank_acc,
        record_type: :expense,
        expense_category: :food_beverage,
        amount: Money.new(1_000_000_00, 'IDR'),
        recorded_at: Date.current
      )
      liquid = Money.new(5_000_000_00, 'IDR')
      res = described_class.burn_and_runway(user, liquid)
      expect(res[:monthly_burn_rate]).to eq(Money.new(1_000_000_00, 'IDR'))
      expect(res[:runway_months]).to eq(5.0)
    end
  end
end
