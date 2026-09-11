# == Schema Information
#
# Table name: finance_saving_contributions
#
#  id             :string           not null, primary key
#  amount_cents   :decimal(15, 2)
#  contributed_at :date
#  created_at     :datetime         not null
#  currency       :string           default("IDR")
#  notes          :text
#  saving_id      :string           not null
#  updated_at     :datetime         not null
#

# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Finance::SavingContribution, type: :model do
  describe 'associations' do
    it { is_expected.to belong_to(:saving) }
  end

  describe 'validations' do
    it { is_expected.to validate_presence_of(:amount) }
    it { is_expected.to validate_presence_of(:contributed_at) }
  end

  describe 'monetization' do
    it 'monetizes amount' do
      expect(described_class.new(amount_cents: 500_000)).to monetize(:amount)
    end
  end

  describe 'callbacks' do
    let(:saving) { create(:finance_saving, target_amount: 10_000_000, current_amount: 0) }

    it 'updates saving current_amount after contribution' do
      expect do
        create(:finance_saving_contribution, saving: saving, amount: 500_000)
      end.to(change { saving.reload.current_amount_cents })
    end

    it 'reduces saving current_amount on contribution destroy' do
      contribution = create(:finance_saving_contribution, saving: saving, amount: 500_000)
      expect do
        contribution.destroy
      end.to(change { saving.reload.current_amount_cents })
    end
  end
end
