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

require 'rails_helper'

RSpec.describe Finance::Loan, type: :model do
  describe 'associations' do
    it { is_expected.to belong_to(:user) }
    it { is_expected.to have_many(:loan_payments).dependent(:destroy) }
  end

  describe 'validations' do
    it { is_expected.to validate_presence_of(:principal_amount) }
    it { is_expected.to validate_presence_of(:loan_direction) }
  end

  describe 'monetization' do
    it 'monetizes principal_amount' do
      expect(described_class.new(principal_amount_cents: 1000)).to monetize(:principal_amount)
    end

    it 'monetizes total_paid' do
      expect(described_class.new(total_paid_cents: 1000)).to monetize(:total_paid)
    end
  end

  describe 'enums' do
    it { is_expected.to define_enum_for(:loan_direction).with_values(given: 0, received: 1) }
    it {
      is_expected.to define_enum_for(:interest_type).with_prefix(true).with_values(flat: 0, reducing_balance: 1,
                                                                                   none: 2)
    }
  end

  describe 'aasm' do
    let(:loan) { create(:finance_loan) }

    it 'starts in active state' do
      expect(loan.status).to eq('active')
    end

    it 'can transition to paid_off' do
      loan.pay_off!
      expect(loan.status).to eq('paid_off')
    end

    it 'can transition to defaulted' do
      loan.default!
      expect(loan.status).to eq('defaulted')
    end
  end

  describe '#outstanding' do
    let(:loan) { create(:finance_loan, principal_amount: 1000, total_paid: 200) }

    it 'calculates outstanding amount correctly' do
      expect(loan.outstanding.cents).to eq(80_000)
    end
  end

  describe '#progress_percentage' do
    it 'calculates the progress correctly' do
      loan = create(:finance_loan, principal_amount: 1000, total_paid: 250)
      expect(loan.progress_percentage).to eq(25.0)
    end

    it 'caps at 100.0 if paid exceeds principal' do
      loan = create(:finance_loan, principal_amount: 1000, total_paid: 1500)
      expect(loan.progress_percentage).to eq(100.0)
    end

    it 'returns 0.0 if principal is zero or negative' do
      loan = build(:finance_loan, principal_amount_cents: 0)
      expect(loan.progress_percentage).to eq(0.0)
    end
  end

  describe '.ransackable_attributes and .ransackable_associations' do
    it 'returns allowed search attributes and associations' do
      expect(described_class.ransackable_attributes).to include('counterparty_name', 'loan_direction', 'status')
      expect(described_class.ransackable_associations).to include('user', 'loan_payments')
    end
  end
end
