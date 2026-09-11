# == Schema Information
#
# Table name: finance_accounts
#
#  id                    :string           not null, primary key
#  account_type          :integer
#  color                 :string
#  created_at            :datetime         not null
#  currency              :string           default("IDR")
#  deleted_at            :datetime
#  icon                  :string
#  initial_balance_cents :decimal(15, 2)
#  is_default            :boolean          default(FALSE)
#  name                  :string
#  notes                 :text
#  status                :integer          default(0)
#  updated_at            :datetime         not null
#  user_id               :integer          not null
#

# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Finance::Account, type: :model do
  describe 'associations' do
    it { is_expected.to belong_to(:user) }
    it { is_expected.to have_many(:records).dependent(:destroy) }
  end

  describe 'validations' do
    it { is_expected.to validate_presence_of(:name) }
    it { is_expected.to validate_presence_of(:account_type) }
  end

  describe 'monetization' do
    it 'monetizes initial_balance' do
      expect(described_class.new(initial_balance_cents: 1000)).to monetize(:initial_balance)
    end
  end

  describe 'scopes' do
    describe '.active' do
      let!(:active_account) { create(:finance_account, status: :active) }
      let!(:inactive_account) { create(:finance_account, status: :inactive) }

      it 'includes active accounts' do
        expect(described_class.active).to include(active_account)
      end

      it 'excludes inactive accounts' do
        expect(described_class.active).not_to include(inactive_account)
      end
    end
  end

  describe '#balance' do
    let(:account) { create(:finance_account, initial_balance: 1000) }

    it 'calculates balance correctly' do
      create(:finance_record, :income, account: account, amount: 500)
      create(:finance_record, :expense, account: account, amount: 200)

      expect(account.balance.cents).to eq(130_000)
    end
  end

  describe '#set_as_default!' do
    let(:user) { create(:user, :confirmed) }
    let!(:account1) { create(:finance_account, user: user, is_default: true) }
    let!(:account2) { create(:finance_account, user: user, is_default: false) }

    it 'sets target account as default and unsets others' do
      account2.set_as_default!
      expect(account2.reload.is_default).to be true
      expect(account1.reload.is_default).to be false
    end
  end

  describe '.ransackable_attributes and .ransackable_associations' do
    it 'returns allowed search attributes and associations' do
      expect(described_class.ransackable_attributes).to include('name', 'account_type', 'status')
      expect(described_class.ransackable_associations).to include('user', 'records')
    end
  end
end
