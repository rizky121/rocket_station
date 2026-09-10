# frozen_string_literal: true

module Finance
  class LoanPayment < ApplicationRecord
    monetize :amount_cents, allow_nil: true

    belongs_to :loan, class_name: 'Finance::Loan'

    enum :payment_type, { principal: 0, interest: 1, combined: 2 }

    validates :payment_type, presence: true
    validates :amount, presence: true
    validates :paid_at, presence: true

    after_create :update_loan_total_paid
    after_destroy :update_loan_total_paid

    private

    def update_loan_total_paid
      loan.update(total_paid_cents: loan.loan_payments.sum(:amount_cents))
    end
  end
end

# == Schema Information
#
# Table name: finance_loan_payments
#
#  id           :uuid             not null, primary key
#  loan_id      :uuid             not null
#  payment_type :integer
#  amount_cents :decimal(15, 2)
#  paid_at      :date
#  notes        :text
#  created_at   :datetime         not null
#  updated_at   :datetime         not null
#
# Indexes
#
#  index_finance_loan_payments_on_loan_id  (loan_id)
#
