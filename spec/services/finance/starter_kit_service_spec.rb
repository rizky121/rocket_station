# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Finance::StarterKitService, type: :service do
  let(:user) { create(:user) }
  let!(:account) { create(:finance_account, user: user) }

  describe '.generate_for' do
    it 'creates default plannings and record templates for the user' do
      expect do
        described_class.generate_for(user)
      end.to change { user.finance_plannings.count }.by(5)
                                                    .and change { user.finance_record_templates.count }.by(3)

      expect(user.finance_plannings.pluck(:expense_category)).to include('food_beverage', 'housing')
      expect(user.finance_record_templates.pluck(:name)).to include('Monthly Office / Home Internet',
                                                                    'Base Monthly Salary')
    end

    it 'is idempotent and does not duplicate existing plannings or templates' do
      described_class.generate_for(user)

      expect do
        described_class.generate_for(user)
      end.not_to change(user.finance_plannings, :count)
    end
  end
end
