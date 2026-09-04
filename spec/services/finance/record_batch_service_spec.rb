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
  end
end
