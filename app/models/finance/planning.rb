# frozen_string_literal: true

module Finance
  class Planning < ApplicationRecord
    include AASM
    acts_as_paranoid

    monetize :planned_amount_cents, allow_nil: true

    belongs_to :user

    enum :record_type, { income: 0, expense: 1 }
    enum :income_category, {
      salary: 0, freelance: 1, business: 2, investment_return: 3, rental: 4,
      gift: 5, bonus: 6, refund: 7, other_income: 8
    }
    enum :expense_category, {
      food_beverage: 0, transportation: 1, housing: 2, utilities: 3, healthcare: 4,
      education: 5, entertainment: 6, clothing: 7, personal_care: 8, insurance_premium: 9,
      loan_payment: 10, savings_transfer: 11, tax_payment: 12, shopping: 13, travel: 14,
      charity: 15, subscription: 16, other_expense: 17
    }
    enum :period_type, { daily: 0, weekly: 1, monthly: 2, yearly: 3, custom: 4 }
    enum :status, { draft: 0, active: 1, completed: 2, cancelled: 3 }

    aasm column: :status, enum: true do
      state :draft, initial: true
      state :active, :completed, :cancelled

      event :activate do
        transitions from: :draft, to: :active
      end

      event :complete do
        transitions from: :active, to: :completed
      end

      event :cancel do
        transitions from: %i[draft active], to: :cancelled
      end
    end

    validates :name, presence: true
    validates :planned_amount, presence: true
    validates :starts_at, presence: true
    validates :ends_at, presence: true
    validates :user_id, presence: true

    def actual_amount
      records = user.finance_records.where(record_type: record_type)
      records = records.where(income_category: income_category) if income?
      records = records.where(expense_category: expense_category) if expense?
      records = records.where(recorded_at: starts_at..ends_at)
      
      Money.new(records.sum(:amount_cents))
    end

    def progress_percentage
      return 0 if planned_amount.to_f <= 0
      (actual_amount.to_f / planned_amount.to_f * 100).round(2)
    end
  end
end
