# == Schema Information
#
# Table name: finance_records
#
#  id                     :string           not null, primary key
#  account_id             :string           not null
#  amount_cents           :decimal(15, 2)
#  attachments_data       :text
#  created_at             :datetime         not null
#  currency               :string           default("IDR")
#  deleted_at             :datetime
#  description            :text
#  expense_category       :integer
#  income_category        :integer
#  metadata               :json
#  record_template_id     :string
#  record_type            :integer
#  recorded_at            :datetime
#  reference_no           :string
#  transfer_to_account_id :string
#  updated_at             :datetime         not null
#  user_id                :integer          not null
#

# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Finance::Record, type: :model do
  describe 'associations' do
    it { is_expected.to belong_to(:user) }
    it { is_expected.to belong_to(:account) }
  end

  describe 'validations' do
    it { is_expected.to validate_presence_of(:record_type) }
    it { is_expected.to validate_presence_of(:amount) }
    it { is_expected.to validate_presence_of(:recorded_at) }

    context 'when income' do
      subject { build(:finance_record, record_type: :income) }
      it { is_expected.to validate_presence_of(:income_category) }
    end

    context 'when expense' do
      subject { build(:finance_record, record_type: :expense) }
      it { is_expected.to validate_presence_of(:expense_category) }
    end

    context 'when transfer' do
      subject { build(:finance_record, record_type: :transfer) }
      it { is_expected.to validate_presence_of(:transfer_to_account_id) }
    end
  end

  describe 'monetization' do
    it 'monetizes amount' do
      expect(described_class.new(amount_cents: 1000)).to monetize(:amount)
    end
  end

  describe 'enums' do
    it { is_expected.to define_enum_for(:record_type).with_values(income: 0, expense: 1, transfer: 2) }
  end

  describe '.ransackable_attributes and .ransackable_associations' do
    it 'returns allowed search attributes and associations' do
      expect(described_class.ransackable_attributes).to include('description', 'record_type', 'recorded_at')
      expect(described_class.ransackable_associations).to include('user', 'account')
    end
  end
end
