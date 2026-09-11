# == Schema Information
#
# Table name: finance_record_templates
#
#  id                   :string           not null, primary key
#  account_id           :string
#  amount_cents         :decimal(15, 2)
#  created_at           :datetime         not null
#  currency             :string           default("IDR")
#  deleted_at           :datetime
#  description          :text
#  expense_category     :integer
#  income_category      :integer
#  last_generated_at    :datetime
#  metadata             :json
#  name                 :string
#  record_type          :integer
#  recurrence_day       :integer
#  recurrence_ends_at   :date
#  recurrence_month     :integer
#  recurrence_starts_at :date
#  recurrence_type      :integer
#  recurring            :boolean          default(FALSE)
#  updated_at           :datetime         not null
#  user_id              :integer          not null
#

# frozen_string_literal: true

require 'rails_helper'

# Per plan: RecordTemplate has record_type = income, expense (no transfer)
# account is optional. No 'amount' presence validation per plan (only name, record_type required).
RSpec.describe Finance::RecordTemplate, type: :model do
  describe 'associations' do
    it { is_expected.to belong_to(:user) }
    it { is_expected.to belong_to(:account).optional }
    it { is_expected.to have_many(:records).dependent(:nullify) }
  end

  describe 'validations' do
    it { is_expected.to validate_presence_of(:name) }
    it { is_expected.to validate_presence_of(:record_type) }

    context 'when recurring' do
      subject { build(:finance_record_template, recurring: true) }
      it { is_expected.to validate_presence_of(:recurrence_type) }
    end
  end

  describe 'monetization' do
    it 'monetizes amount' do
      expect(described_class.new(amount_cents: 25_000)).to monetize(:amount)
    end
  end

  describe 'enums' do
    it { is_expected.to define_enum_for(:record_type).with_values(income: 0, expense: 1) }
    it { is_expected.to define_enum_for(:recurrence_type).with_values(daily: 0, weekly: 1, monthly: 2, yearly: 3) }
  end

  describe 'scopes' do
    describe '.recurring' do
      let!(:recurring_template) { create(:finance_record_template, recurring: true, recurrence_type: :monthly) }
      let!(:one_time_template) { create(:finance_record_template, recurring: false) }

      it 'returns only recurring templates' do
        expect(described_class.recurring).to include(recurring_template)
        expect(described_class.recurring).not_to include(one_time_template)
      end
    end
  end

  describe '.ransackable_attributes and .ransackable_associations' do
    it 'returns allowed search attributes and associations' do
      expect(described_class.ransackable_attributes).to include('name', 'record_type', 'description')
      expect(described_class.ransackable_associations).to include('user', 'account')
    end
  end
end
