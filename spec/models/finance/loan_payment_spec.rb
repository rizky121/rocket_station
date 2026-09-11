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

# frozen_string_literal: true

require 'rails_helper'

# Per plan: LoanPayment has payment_type (principal/interest/combined) and a single 'amount' column.
# There is no separate principal_amount/interest_amount/total_amount columns.
RSpec.describe Finance::LoanPayment, type: :model do
  describe 'associations' do
    it { is_expected.to belong_to(:loan) }
  end

  describe 'validations' do
    it { is_expected.to validate_presence_of(:payment_type) }
    it { is_expected.to validate_presence_of(:amount) }
    it { is_expected.to validate_presence_of(:paid_at) }
  end

  describe 'monetization' do
    it 'monetizes amount' do
      expect(described_class.new(amount_cents: 1_000_000)).to monetize(:amount)
    end
  end

  describe 'enums' do
    it { is_expected.to define_enum_for(:payment_type).with_values(principal: 0, interest: 1, combined: 2) }
  end

  describe 'callbacks' do
    let(:loan) { create(:finance_loan, principal_amount: 100_000_000, total_paid: 0) }

    it 'updates loan total_paid after payment creation' do
      expect do
        create(:finance_loan_payment, loan: loan, payment_type: :principal, amount: 1_000_000)
      end.to(change { loan.reload.total_paid_cents })
    end
  end
end
