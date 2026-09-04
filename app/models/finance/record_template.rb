# frozen_string_literal: true

module Finance
  class RecordTemplate < ApplicationRecord
    acts_as_paranoid

    monetize :amount_cents, allow_nil: true

    belongs_to :user
    belongs_to :account, class_name: 'Finance::Account', optional: true

    has_many :records, class_name: 'Finance::Record', dependent: :nullify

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
    enum :recurrence_type, { daily: 0, weekly: 1, monthly: 2, yearly: 3 }

    validates :name, presence: true
    validates :record_type, presence: true
    validates :user_id, presence: true
    validates :recurrence_type, presence: true, if: :recurring?

    scope :recurring, -> { where(recurring: true) }

    def self.ransackable_attributes(_auth_object = nil)
      %w[account_id amount_cents created_at deleted_at description expense_category id income_category
         last_generated_at name record_type recurrence_day recurrence_ends_at recurrence_month
         recurrence_starts_at recurrence_type recurring updated_at user_id]
    end

    def self.ransackable_associations(_auth_object = nil)
      %w[account records user]
    end
  end
end

# == Schema Information
#
# Table name: finance_record_templates
#
#  id                   :uuid             not null, primary key
#  user_id              :integer          not null
#  account_id           :uuid
#  name                 :string
#  record_type          :integer
#  income_category      :integer
#  expense_category     :integer
#  amount_cents         :decimal(15, 2)
#  description          :text
#  recurring            :boolean          default(FALSE)
#  recurrence_type      :integer
#  recurrence_day       :integer
#  recurrence_month     :integer
#  recurrence_starts_at :date
#  recurrence_ends_at   :date
#  last_generated_at    :datetime
#  metadata             :jsonb
#  deleted_at           :datetime
#  created_at           :datetime         not null
#  updated_at           :datetime         not null
#
# Indexes
#
#  index_finance_record_templates_on_account_id  (account_id)
#  index_finance_record_templates_on_deleted_at  (deleted_at)
#  index_finance_record_templates_on_user_id     (user_id)
#
