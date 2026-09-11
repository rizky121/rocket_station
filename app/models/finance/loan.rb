# == Schema Information
#
# Table name: finance_loans
#
#  id                     :string           not null, primary key
#  counterparty_name      :string
#  counterparty_user_id   :integer
#  created_at             :datetime         not null
#  currency               :string           default("IDR")
#  deleted_at             :datetime
#  disbursed_at           :date
#  documents_data         :text
#  due_at                 :date
#  interest_rate          :decimal(8, 4)
#  interest_type          :integer
#  loan_direction         :integer
#  notes                  :text
#  principal_amount_cents :decimal(15, 2)
#  status                 :integer          default(0)
#  total_paid_cents       :decimal(15, 2)   default(0.0)
#  updated_at             :datetime         not null
#  user_id                :integer          not null
#

# frozen_string_literal: true

module Finance
  class Loan < ApplicationRecord
    include AASM
    include AttachmentUploader::Attachment(:documents)

    acts_as_paranoid
    has_paper_trail

    monetize :principal_amount_cents, allow_nil: true
    monetize :total_paid_cents, allow_nil: true

    belongs_to :user
    belongs_to :counterparty_user, class_name: 'User', optional: true

    has_many :loan_payments, class_name: 'Finance::LoanPayment', dependent: :destroy

    enum :loan_direction, { given: 0, received: 1 }
    enum :interest_type, { flat: 0, reducing_balance: 1, none: 2 }, prefix: true
    enum :status, { active: 0, paid_off: 1, defaulted: 2, written_off: 3 }

    aasm column: :status, enum: true do
      state :active, initial: true
      state :paid_off, :defaulted, :written_off

      event :pay_off do
        transitions from: :active, to: :paid_off
      end

      event :default do
        transitions from: :active, to: :defaulted
      end

      event :write_off do
        transitions from: %i[active defaulted], to: :written_off
      end
    end

    validates :loan_direction, presence: true
    validates :principal_amount, presence: true
    validates :user_id, presence: true

    def outstanding
      (principal_amount || Money.new(0)) - (total_paid || Money.new(0))
    end

    def repayment_progress_percentage
      principal = principal_amount_cents.to_i
      paid = total_paid_cents.to_i
      principal.positive? ? [(paid.to_f / principal * 100).round(1), 100.0].min : 0.0
    end
    alias progress_percentage repayment_progress_percentage

    def self.ransackable_attributes(_auth_object = nil)
      %w[counterparty_name counterparty_user_id created_at currency deleted_at disbursed_at due_at id interest_rate
         interest_type loan_direction notes principal_amount_cents status total_paid_cents updated_at user_id]
    end

    def self.ransackable_associations(_auth_object = nil)
      %w[counterparty_user loan_payments user]
    end
  end
end
