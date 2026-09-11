# == Schema Information
#
# Table name: finance_savings
#
#  id                   :string           not null, primary key
#  account_id           :string           not null
#  color                :string
#  created_at           :datetime         not null
#  currency             :string           default("IDR")
#  current_amount_cents :decimal(15, 2)   default(0.0)
#  deleted_at           :datetime
#  icon                 :string
#  name                 :string
#  notes                :text
#  status               :integer          default(0)
#  target_amount_cents  :decimal(15, 2)
#  target_date          :date
#  updated_at           :datetime         not null
#  user_id              :integer          not null
#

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

    def progress_percentage
      return 0 if target_amount.blank? || target_amount.cents.to_i.zero?

      ((current_amount&.cents.to_f || 0) / target_amount.cents * 100).round(1)
    end

    def remaining_amount
      return Money.new(0) if target_amount.blank?

      diff = target_amount.cents - (current_amount&.cents || 0)
      Money.new([diff, 0].max)
    end

    def self.ransackable_attributes(_auth_object = nil)
      %w[account_id color created_at currency current_amount_cents deleted_at icon id name notes status
         target_amount_cents target_date updated_at user_id]
    end

    def self.ransackable_associations(_auth_object = nil)
      %w[account saving_contributions user]
    end
  end
end
