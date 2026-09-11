# == Schema Information
#
# Table name: finance_savings
#
#  id                   :string           not null, primary key
#  account_id           :string           not null
#  color                :string
#  created_at           :datetime         not null
#  currency             :string           default("IDR")
#  current_amount_cents :decimal(15, 2)   default(0.0)
#  deleted_at           :datetime
#  icon                 :string
#  name                 :string
#  notes                :text
#  status               :integer          default(0)
#  target_amount_cents  :decimal(15, 2)
#  target_date          :date
#  updated_at           :datetime         not null
#  user_id              :integer          not null
#

# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Finance::Saving, type: :model do
  describe 'associations' do
    it { is_expected.to belong_to(:user) }
    it { is_expected.to belong_to(:account) }
    it { is_expected.to have_many(:saving_contributions).dependent(:destroy) }
  end

  describe 'validations' do
    it { is_expected.to validate_presence_of(:name) }
    it { is_expected.to validate_presence_of(:target_amount) }
  end

  describe 'monetization' do
    it 'monetizes target_amount' do
      expect(described_class.new(target_amount_cents: 1000)).to monetize(:target_amount)
    end

    it 'monetizes current_amount' do
      expect(described_class.new(current_amount_cents: 1000)).to monetize(:current_amount)
    end
  end

  describe 'aasm' do
    let(:saving) { create(:finance_saving) }

    it 'starts in active state' do
      expect(saving.status).to eq('active')
    end

    it 'can transition to completed' do
      saving.complete!
      expect(saving.status).to eq('completed')
    end

    it 'can transition to paused and resume' do
      saving.pause!
      expect(saving.status).to eq('paused')
      saving.resume!
      expect(saving.status).to eq('active')
    end

    it 'can transition to cancelled from active and paused' do
      saving.cancel!
      expect(saving.status).to eq('cancelled')

      saving2 = create(:finance_saving, status: :paused)
      saving2.cancel!
      expect(saving2.status).to eq('cancelled')
    end
  end

  describe '#progress_percentage' do
    it 'returns calculated percentage' do
      saving = create(:finance_saving, target_amount: 1000, current_amount: 250)
      expect(saving.progress_percentage).to eq(25.0)
    end

    it 'returns 0 if target_amount is blank or zero' do
      saving = build(:finance_saving, target_amount_cents: 0, current_amount_cents: 100)
      expect(saving.progress_percentage).to eq(0)
    end
  end

  describe '#remaining_amount' do
    it 'calculates difference between target and current' do
      saving = create(:finance_saving, target_amount: 1000, current_amount: 400)
      expect(saving.remaining_amount.cents).to eq(60_000)
    end

    it 'returns 0 if current exceeds target' do
      saving = create(:finance_saving, target_amount: 1000, current_amount: 1200)
      expect(saving.remaining_amount.cents).to eq(0)
    end

    it 'returns Money 0 if target_amount is blank' do
      saving = build(:finance_saving, target_amount: nil)
      expect(saving.remaining_amount.cents).to eq(0)
    end
  end

  describe '.ransackable_attributes and .ransackable_associations' do
    it 'returns allowed search attributes and associations' do
      expect(described_class.ransackable_attributes).to include('name', 'target_amount_cents', 'status')
      expect(described_class.ransackable_associations).to include('account', 'saving_contributions', 'user')
    end
  end
end
