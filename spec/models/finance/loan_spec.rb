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
end
