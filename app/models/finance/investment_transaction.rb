# frozen_string_literal: true

module Finance
  class InvestmentTransaction < ApplicationRecord
    monetize :amount_cents, allow_nil: true
    monetize :price_per_unit_cents, allow_nil: true

    belongs_to :investment, class_name: 'Finance::Investment'

    enum :transaction_type, { buy: 0, sell: 1, dividend: 2, interest: 3, fee: 4 }

    validates :transaction_type, presence: true
    validates :amount, presence: true
    validates :transacted_at, presence: true

    after_create :update_investment_totals

    private

    def update_investment_totals
      # Simple implementation for Foundation phase
      # In Phase 3 this will be more sophisticated
      new_quantity = investment.investment_transactions.where(transaction_type: :buy).sum(:quantity) -
                     investment.investment_transactions.where(transaction_type: :sell).sum(:quantity)
      new_value = investment.investment_transactions.sum(:amount_cents) # Simplistic
      investment.update(quantity: new_quantity, current_value_cents: new_value)
    end
  end
end

# == Schema Information
#
# Table name: finance_investment_transactions
#
#  id                   :uuid             not null, primary key
#  investment_id        :uuid             not null
#  transaction_type     :integer
#  amount_cents         :decimal(15, 2)
#  quantity             :decimal(20, 6)
#  price_per_unit_cents :decimal(15, 6)
#  transacted_at        :date
#  notes                :text
#  created_at           :datetime         not null
#  updated_at           :datetime         not null
#
# Indexes
#
#  index_finance_investment_transactions_on_investment_id  (investment_id)
#
