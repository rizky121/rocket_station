# frozen_string_literal: true

module Finance
  class Record < ApplicationRecord
    include AttachmentUploader::Attachment(:attachments)

    acts_as_paranoid
    has_paper_trail

    monetize :amount_cents, with_model_currency: :currency, allow_nil: true

    belongs_to :user
    belongs_to :account, class_name: 'Finance::Account'
    belongs_to :record_template, class_name: 'Finance::RecordTemplate', optional: true
    belongs_to :transfer_to_account, class_name: 'Finance::Account', optional: true

    enum :record_type, { income: 0, expense: 1, transfer: 2 }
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

    validates :amount, presence: true
    validates :recorded_at, presence: true
    validates :record_type, presence: true
    validates :user_id, presence: true
    validates :account_id, presence: true

    validates :income_category, presence: true, if: :income?
    validates :expense_category, presence: true, if: :expense?
    validates :transfer_to_account_id, presence: true, if: :transfer?

    def self.ransackable_attributes(_auth_object = nil)
      %w[account_id amount_cents created_at description expense_category id income_category record_template_id
         record_type recorded_at reference_no transfer_to_account_id updated_at user_id]
    end

    def self.ransackable_associations(_auth_object = nil)
      %w[account record_template transfer_to_account user]
    end
  end
end

# == Schema Information
#
# Table name: finance_records
#
#  id                     :uuid             not null, primary key
#  user_id                :integer          not null
#  account_id             :uuid             not null
#  record_template_id     :uuid
#  record_type            :integer
#  income_category        :integer
#  expense_category       :integer
#  amount_cents           :decimal(15, 2)
#  recorded_at            :datetime
#  description            :text
#  reference_no           :string
#  attachments_data       :text
#  transfer_to_account_id :uuid
#  metadata               :jsonb
#  deleted_at             :datetime
#  created_at             :datetime         not null
#  updated_at             :datetime         not null
#
# Indexes
#
#  index_finance_records_on_account_id              (account_id)
#  index_finance_records_on_deleted_at              (deleted_at)
#  index_finance_records_on_record_template_id      (record_template_id)
#  index_finance_records_on_transfer_to_account_id  (transfer_to_account_id)
#  index_finance_records_on_user_id                 (user_id)
#
