# == Schema Information
#
# Table name: finance_investments
#
#  id                   :string           not null, primary key
#  average_price_cents  :decimal(15, 6)
#  created_at           :datetime         not null
#  currency             :string           default("IDR")
#  current_value_cents  :decimal(15, 2)
#  deleted_at           :datetime
#  initial_amount_cents :decimal(15, 2)
#  investment_type      :integer
#  metadata             :json
#  name                 :string
#  notes                :text
#  platform             :string
#  quantity             :decimal(20, 6)
#  started_at           :date
#  status               :integer          default(0)
#  updated_at           :datetime         not null
#  user_id              :integer          not null
#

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
      (current_value || Money.new(0)) - (initial_amount || Money.new(0))
    end

    def gain_loss_percentage
      init_cents = initial_amount&.cents.to_f
      return 0.0 if init_cents <= 0

      ((gain_loss.cents.to_f / init_cents) * 100).round(2)
    end

    def self.ransackable_attributes(_auth_object = nil)
      %w[average_price_cents created_at currency current_value_cents deleted_at id initial_amount_cents investment_type
         name notes platform quantity started_at status updated_at user_id]
    end

    def self.ransackable_associations(_auth_object = nil)
      %w[investment_transactions user]
    end
  end
end
