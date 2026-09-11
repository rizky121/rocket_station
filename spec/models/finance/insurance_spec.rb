# == Schema Information
#
# Table name: finance_insurances
#
#  id                    :string           not null, primary key
#  beneficiary           :string
#  coverage_amount_cents :decimal(15, 2)
#  created_at            :datetime         not null
#  currency              :string           default("IDR")
#  deleted_at            :datetime
#  documents_data        :text
#  ends_at               :date
#  insurance_type        :integer
#  name                  :string
#  next_payment_at       :date
#  notes                 :text
#  policy_number         :string
#  premium_amount_cents  :decimal(15, 2)
#  premium_period        :integer
#  provider              :string
#  starts_at             :date
#  status                :integer          default(0)
#  updated_at            :datetime         not null
#  user_id               :integer          not null
#

# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Finance::Insurance, type: :model do
  describe 'associations' do
    it { is_expected.to belong_to(:user) }
  end

  describe 'validations' do
    it { is_expected.to validate_presence_of(:name) }
    it { is_expected.to validate_presence_of(:provider) }
    it { is_expected.to validate_presence_of(:insurance_type) }
  end

  describe 'monetization' do
    it 'monetizes premium_amount' do
      expect(described_class.new(premium_amount_cents: 500_000)).to monetize(:premium_amount)
    end

    it 'monetizes coverage_amount' do
      expect(described_class.new(coverage_amount_cents: 100_000_000)).to monetize(:coverage_amount)
    end
  end

  describe 'enums' do
    it do
      is_expected.to define_enum_for(:insurance_type).with_values(
        life: 0, health: 1, vehicle: 2, property: 3, education: 4, other: 5
      )
    end
    it {
      is_expected.to define_enum_for(:premium_period).with_values(monthly: 0, quarterly: 1, semi_annual: 2, annual: 3)
    }
    it { is_expected.to define_enum_for(:status).with_values(active: 0, expired: 1, cancelled: 2, claimed: 3) }
  end

  describe 'aasm' do
    let(:insurance) { create(:finance_insurance) }

    it 'starts in active state' do
      expect(insurance.status).to eq('active')
    end

    it 'can transition to expired' do
      insurance.expire!
      expect(insurance.status).to eq('expired')
    end

    it 'can transition to cancelled' do
      insurance.cancel!
      expect(insurance.status).to eq('cancelled')
    end

    it 'can transition to claimed' do
      insurance.claim!
      expect(insurance.status).to eq('claimed')
    end
  end

  describe '.ransackable_attributes and .ransackable_associations' do
    it 'returns allowed search attributes and associations' do
      expect(described_class.ransackable_attributes).to include('name', 'provider', 'insurance_type')
      expect(described_class.ransackable_associations).to include('user')
    end
  end
end
