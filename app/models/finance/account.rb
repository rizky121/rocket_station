# frozen_string_literal: true

module Finance
  class Account < ApplicationRecord
    acts_as_paranoid

    monetize :initial_balance_cents, with_model_currency: :currency, allow_nil: true

    belongs_to :user

    has_many :records, class_name: 'Finance::Record', dependent: :destroy
    has_many :record_templates, class_name: 'Finance::RecordTemplate', dependent: :nullify
    has_many :savings, class_name: 'Finance::Saving', dependent: :destroy

    enum :account_type, { cash: 0, bank: 1, credit_card: 2, e_wallet: 3, investment: 4, loan: 5, other: 6 }
    enum :status, { active: 0, inactive: 1, archived: 2 }

    validates :name, presence: true
    validates :account_type, presence: true
    validates :user_id, presence: true

    scope :active, -> { where(status: :active) }

    alias_attribute :description, :notes

    def balance
      total_cents = initial_balance_cents.to_i + 
                    records.income.sum(:amount_cents).to_i - 
                    records.expense.sum(:amount_cents).to_i
      Money.new(total_cents, currency || 'IDR')
    end
  end
end
