# == Schema Information
#
# Table name: finance_taxes
#
#  id                   :string           not null, primary key
#  created_at           :datetime         not null
#  currency             :string           default("IDR")
#  deductions_cents     :decimal(15, 2)
#  deleted_at           :datetime
#  documents_data       :text
#  due_at               :date
#  filed_at             :date
#  gross_income_cents   :decimal(15, 2)
#  notes                :text
#  refund_amount_cents  :decimal(15, 2)
#  status               :integer          default(0)
#  tax_amount_cents     :decimal(15, 2)
#  tax_paid_cents       :decimal(15, 2)
#  tax_rate             :decimal(8, 4)
#  tax_type             :integer
#  tax_year             :integer
#  taxable_income_cents :decimal(15, 2)
#  updated_at           :datetime         not null
#  user_id              :integer          not null
#

# frozen_string_literal: true

require 'rails_helper'

# Per plan: Tax has tax_type enum = income_tax, vat, property_tax, other
# No 'name' column per migration/schema. Uses tax_year as primary identifier.
# Status enum: draft, filed, paid, refunded, overdue
RSpec.describe Finance::Tax, type: :model do
  describe 'associations' do
    it { is_expected.to belong_to(:user) }
  end

  describe 'validations' do
    it { is_expected.to validate_presence_of(:tax_year) }
    it { is_expected.to validate_presence_of(:tax_type) }
  end

  describe 'monetization' do
    it 'monetizes gross_income' do
      expect(described_class.new(gross_income_cents: 50_000_000)).to monetize(:gross_income)
    end

    it 'monetizes tax_amount' do
      expect(described_class.new(tax_amount_cents: 2_000_000)).to monetize(:tax_amount)
    end

    it 'monetizes tax_paid' do
      expect(described_class.new(tax_paid_cents: 1_000_000)).to monetize(:tax_paid)
    end
  end

  describe 'enums' do
    it { is_expected.to define_enum_for(:tax_type).with_values(income_tax: 0, vat: 1, property_tax: 2, other: 3) }
    it { is_expected.to define_enum_for(:status).with_values(draft: 0, filed: 1, paid: 2, refunded: 3, overdue: 4) }
  end

  describe 'aasm' do
    let(:tax) { create(:finance_tax) }

    it 'starts in draft state' do
      expect(tax.status).to eq('draft')
    end

    it 'can transition to filed' do
      tax.file!
      expect(tax.status).to eq('filed')
    end

    it 'can transition to paid from draft' do
      tax.pay!
      expect(tax.status).to eq('paid')
    end

    it 'can transition to paid from filed' do
      tax.file!
      tax.pay!
      expect(tax.status).to eq('paid')
    end

    it 'can transition to overdue' do
      tax.mark_overdue!
      expect(tax.status).to eq('overdue')
    end

    it 'can transition to refunded from paid' do
      tax.pay!
      tax.refund!
      expect(tax.status).to eq('refunded')
    end
  end

  describe '.ransackable_attributes and .ransackable_associations' do
    it 'returns allowed search attributes and associations' do
      expect(described_class.ransackable_attributes).to include('tax_year', 'tax_type', 'status')
      expect(described_class.ransackable_associations).to include('user')
    end
  end

  describe 'before_save callback' do
    let(:user) { create(:user) }
    let(:tax) do
      build(:finance_tax,
            user: user,
            gross_income: 50_000_000,
            deductions: 5_000_000,
            taxable_income: nil)
    end

    it 'computes taxable_income before save' do
      tax.save!
      expect(tax.taxable_income_cents).to eq(45_000_000 * 100)
    end
  end
end
