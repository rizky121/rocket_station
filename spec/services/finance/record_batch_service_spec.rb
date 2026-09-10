# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Finance::RecordBatchService do
  let(:user) { create(:user) }
  let(:account) { user.finance_accounts.create!(name: 'Wallet', account_type: :cash, currency: 'IDR') }
  let(:record_params) do
    ActionController::Parameters.new(
      account_id: account.id,
      record_type: 'expense',
      expense_category: 'food_beverage',
      amount: '25000',
      description: 'Daily Coffee'
    ).permit!
  end

  describe '.create_batch' do
    it 'creates records across multiple dates within a transaction' do
      dates = %w[2026-08-01 2026-08-02 2026-08-03]
      result = described_class.create_batch(user: user, record_params: record_params, date_strings: dates)

      expect(result[:success]).to be true
      expect(result[:count]).to eq(3)
      expect(user.finance_records.count).to eq(3)
    end

    it 'falls back to Time.current when date string cannot be parsed' do
      result = described_class.create_batch(user: user, record_params: record_params,
                                            date_strings: ['not-a-valid-date'])
      expect(result[:success]).to be true
      expect(user.finance_records.last.recorded_at.to_date).to eq(Date.current)
    end

    it 'returns failure when record validation fails' do
      invalid_params = ActionController::Parameters.new(
        account_id: nil,
        record_type: 'expense',
        amount: nil
      ).permit!

      result = described_class.create_batch(user: user, record_params: invalid_params, date_strings: ['2026-08-01'])
      expect(result[:success]).to be false
      expect(result[:error]).to be_present
    end
  end
end
