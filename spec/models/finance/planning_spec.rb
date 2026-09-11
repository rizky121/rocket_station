# == Schema Information
#
# Table name: finance_plannings
#
#  id                   :string           not null, primary key
#  created_at           :datetime         not null
#  deleted_at           :datetime
#  ends_at              :date
#  expense_category     :integer
#  income_category      :integer
#  name                 :string
#  notes                :text
#  period_type          :integer
#  planned_amount_cents :decimal(15, 2)
#  record_type          :integer
#  starts_at            :date
#  status               :integer          default(0)
#  updated_at           :datetime         not null
#  user_id              :integer          not null
#

# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Finance::Planning, type: :model do
  describe 'associations' do
    it { is_expected.to belong_to(:user) }
  end

  describe 'validations' do
    it { is_expected.to validate_presence_of(:name) }
    it { is_expected.to validate_presence_of(:planned_amount) }
    it { is_expected.to validate_presence_of(:starts_at) }
    it { is_expected.to validate_presence_of(:ends_at) }
  end

  describe 'monetization' do
    it 'monetizes planned_amount' do
      expect(described_class.new(planned_amount_cents: 1_000_000)).to monetize(:planned_amount)
    end
  end

  describe 'enums' do
    it { is_expected.to define_enum_for(:record_type).with_values(income: 0, expense: 1) }
    it {
      is_expected.to define_enum_for(:period_type).with_values(daily: 0, weekly: 1, monthly: 2, yearly: 3, custom: 4)
    }
    it { is_expected.to define_enum_for(:status).with_values(draft: 0, active: 1, completed: 2, cancelled: 3) }
  end

  describe 'aasm' do
    let(:planning) { create(:finance_planning) }

    it 'starts in draft state' do
      expect(planning.status).to eq('draft')
    end

    it 'can transition to active' do
      planning.activate!
      expect(planning.status).to eq('active')
    end

    it 'can transition to completed from active' do
      planning.activate!
      planning.complete!
      expect(planning.status).to eq('completed')
    end

    it 'can transition to cancelled' do
      planning.cancel!
      expect(planning.status).to eq('cancelled')
    end
  end

  describe '.ransackable_attributes and .ransackable_associations' do
    it 'returns allowed search attributes and associations' do
      expect(described_class.ransackable_attributes).to include('name', 'record_type', 'status')
      expect(described_class.ransackable_associations).to include('user')
    end
  end
end
