# frozen_string_literal: true

module Finance
  class Investment < ApplicationRecord
    include AASM
    acts_as_paranoid
    has_paper_trail

    monetize :initial_amount_cents, allow_nil: true
    monetize :current_value_cents, allow_nil: true
    monetize :average_price_cents, allow_nil: true

    belongs_to :user

    has_many :investment_transactions, class_name: 'Finance::InvestmentTransaction', dependent: :destroy

    enum :investment_type, { stock: 0, mutual_fund: 1, crypto: 2, bonds: 3, gold: 4, real_estate: 5, p2p: 6, other: 7 }
    enum :status, { active: 0, closed: 1, suspended: 2 }

    aasm column: :status, enum: true do
      state :active, initial: true
      state :closed, :suspended

      event :close do
        transitions from: :active, to: :closed
      end

      event :suspend do
        transitions from: :active, to: :suspended
      end

      event :resume do
        transitions from: :suspended, to: :active
      end
    end

    validates :name, presence: true
    validates :investment_type, presence: true
    validates :user_id, presence: true

    def gain_loss
      current_value - initial_amount
    end

    def gain_loss_percentage
      return 0 if initial_amount.to_f <= 0
      (gain_loss.to_f / initial_amount.to_f * 100).round(2)
    end
  end
end
