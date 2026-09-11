# == Schema Information
#
# Table name: finance_accounts
#
#  id                    :string           not null, primary key
#  account_type          :integer
#  color                 :string
#  created_at            :datetime         not null
#  currency              :string           default("IDR")
#  deleted_at            :datetime
#  icon                  :string
#  initial_balance_cents :decimal(15, 2)
#  is_default            :boolean          default(FALSE)
#  name                  :string
#  notes                 :text
#  status                :integer          default(0)
#  updated_at            :datetime         not null
#  user_id               :integer          not null
#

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
      income_cents = records.income.sum(:amount_cents).to_i
      expense_cents = records.expense.sum(:amount_cents).to_i
      transfers_out_cents = records.transfer.sum(:amount_cents).to_i
      transfers_in_cents = user.finance_records.where(transfer_to_account_id: id).sum(:amount_cents).to_i

      total_cents = initial_balance_cents.to_i + income_cents - expense_cents - transfers_out_cents + transfers_in_cents
      Money.new(total_cents, currency || 'IDR')
    end

    def set_as_default!
      transaction do
        user.finance_accounts.where.not(id: id).update_all(is_default: false)
        update!(is_default: true)
      end
    end

    def self.ransackable_attributes(_auth_object = nil)
      %w[account_type color created_at currency deleted_at icon id initial_balance_cents is_default name notes status
         updated_at user_id]
    end

    def self.ransackable_associations(_auth_object = nil)
      %w[record_templates records savings user]
    end
  end
end
