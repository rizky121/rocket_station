# frozen_string_literal: true

module Finance
  class Saving < ApplicationRecord
    include AASM
    acts_as_paranoid
    has_paper_trail

    monetize :target_amount_cents, allow_nil: true
    monetize :current_amount_cents, allow_nil: true

    belongs_to :user
    belongs_to :account, class_name: 'Finance::Account'

    has_many :saving_contributions, class_name: 'Finance::SavingContribution', dependent: :destroy
    enum :status, { active: 0, completed: 1, paused: 2, cancelled: 3 }

    aasm column: :status, enum: true do
      state :active, initial: true
      state :completed, :paused, :cancelled

      event :pause do
        transitions from: :active, to: :paused
      end

      event :resume do
        transitions from: :paused, to: :active
      end

      event :complete do
        transitions from: :active, to: :completed
      end

      event :cancel do
        transitions from: %i[active paused], to: :cancelled
      end
    end

    validates :name, presence: true
    validates :target_amount, presence: true
    validates :user_id, presence: true
    validates :account_id, presence: true
  end
end
