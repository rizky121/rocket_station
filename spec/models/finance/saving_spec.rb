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

    it 'can transition to paused' do
      saving.pause!
      expect(saving.status).to eq('paused')
    end
  end
end
