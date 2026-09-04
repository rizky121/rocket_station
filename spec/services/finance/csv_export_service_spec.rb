# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Finance::CsvExportService do
  let(:user) { create(:user) }
  let(:account) { user.finance_accounts.create!(name: 'Main Bank', account_type: :bank, currency: 'IDR') }
  let!(:record) do
    user.finance_records.create!(
      account: account,
      record_type: :expense,
      expense_category: :food_beverage,
      amount: Money.new(50_000_00, 'IDR'),
      recorded_at: Time.current,
      description: 'Lunch'
    )
  end

  describe '.records_csv' do
    it 'generates valid CSV containing headers and record rows' do
      csv = described_class.records_csv([record])
      expect(csv).to include('Date,Type,Category,Account,Amount (IDR),Description,Reference #')
      expect(csv).to include('Expense')
      expect(csv).to include('Food Beverage')
      expect(csv).to include('Lunch')
    end
  end

  describe '.reports_csv' do
    it 'generates valid reports CSV' do
      csv = described_class.reports_csv(user.finance_records)
      expect(csv).to include('Date,Type,Category,Account,Amount (IDR),Description')
      expect(csv).to include('Food Beverage')
    end
  end
end
