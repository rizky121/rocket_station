# == Schema Information
#
# Table name: finance_investment_transactions
#
#  id                   :string           not null, primary key
#  amount_cents         :decimal(15, 2)
#  created_at           :datetime         not null
#  currency             :string           default("IDR")
#  investment_id        :string           not null
#  notes                :text
#  price_per_unit_cents :decimal(15, 6)
#  quantity             :decimal(20, 6)
#  transacted_at        :date
#  transaction_type     :integer
#  updated_at           :datetime         not null
#

# frozen_string_literal: true

require 'rails_helper'

# Per plan: transaction_type enum = buy, sell, dividend, interest, fee (5 values, no 'tax')
RSpec.describe Finance::InvestmentTransaction, type: :model do
  describe 'associations' do
    it { is_expected.to belong_to(:investment) }
  end

  describe 'validations' do
    it { is_expected.to validate_presence_of(:transaction_type) }
    it { is_expected.to validate_presence_of(:amount) }
    it { is_expected.to validate_presence_of(:transacted_at) }
  end

  describe 'monetization' do
    it 'monetizes amount' do
      expect(described_class.new(amount_cents: 1_000_000)).to monetize(:amount)
    end

    it 'monetizes price_per_unit' do
      expect(described_class.new(price_per_unit_cents: 10_000)).to monetize(:price_per_unit)
    end
  end

  describe 'enums' do
    it {
      is_expected.to define_enum_for(:transaction_type).with_values(buy: 0, sell: 1, dividend: 2, interest: 3, fee: 4)
    }
  end

  describe 'callbacks' do
    let(:investment) { create(:finance_investment, initial_amount: 5_000_000, quantity: 0) }

    it 'updates investment current_value after creation' do
      expect do
        create(:finance_investment_transaction, investment: investment, transaction_type: :buy, amount: 1_000_000,
                                                quantity: 10)
      end.to(change { investment.reload.current_value_cents })
    end
  end
end
