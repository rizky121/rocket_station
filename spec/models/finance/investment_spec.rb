# == Schema Information
#
# Table name: finance_investments
#
#  id                   :string           not null, primary key
#  average_price_cents  :decimal(15, 6)
#  created_at           :datetime         not null
#  currency             :string           default("IDR")
#  current_value_cents  :decimal(15, 2)
#  deleted_at           :datetime
#  initial_amount_cents :decimal(15, 2)
#  investment_type      :integer
#  metadata             :json
#  name                 :string
#  notes                :text
#  platform             :string
#  quantity             :decimal(20, 6)
#  started_at           :date
#  status               :integer          default(0)
#  updated_at           :datetime         not null
#  user_id              :integer          not null
#

# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Finance::Investment, type: :model do
  describe 'associations' do
    it { is_expected.to belong_to(:user) }
    it { is_expected.to have_many(:investment_transactions).dependent(:destroy) }
  end

  describe 'validations' do
    it { is_expected.to validate_presence_of(:name) }
    it { is_expected.to validate_presence_of(:investment_type) }
  end

  describe 'monetization' do
    it 'monetizes initial_amount' do
      expect(described_class.new(initial_amount_cents: 5_000_000)).to monetize(:initial_amount)
    end

    it 'monetizes current_value' do
      expect(described_class.new(current_value_cents: 6_000_000)).to monetize(:current_value)
    end
  end

  describe 'enums' do
    it do
      is_expected.to define_enum_for(:investment_type).with_values(
        stock: 0, mutual_fund: 1, crypto: 2, bonds: 3, gold: 4, real_estate: 5, p2p: 6, other: 7
      )
    end
    it { is_expected.to define_enum_for(:status).with_values(active: 0, closed: 1, suspended: 2) }
  end

  describe 'aasm' do
    let(:investment) { create(:finance_investment) }

    it 'starts in active state' do
      expect(investment.status).to eq('active')
    end

    it 'can transition to closed' do
      investment.close!
      expect(investment.status).to eq('closed')
    end

    it 'can transition to suspended' do
      investment.suspend!
      expect(investment.status).to eq('suspended')
    end

    it 'can resume from suspended to active' do
      investment.suspend!
      investment.resume!
      expect(investment.status).to eq('active')
    end
  end

  describe '.ransackable_attributes and .ransackable_associations' do
    it 'returns allowed search attributes and associations' do
      expect(described_class.ransackable_attributes).to include('name', 'investment_type', 'status')
      expect(described_class.ransackable_associations).to include('user', 'investment_transactions')
    end
  end
end
