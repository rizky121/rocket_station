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
#  id           :string           not null, primary key
#  amount_cents :decimal(15, 2)
#  created_at   :datetime         not null
#  currency     :string           default("IDR")
#  loan_id      :string           not null
#  notes        :text
#  paid_at      :date
#  payment_type :integer
#  updated_at   :datetime         not null
#
