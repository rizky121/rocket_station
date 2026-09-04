# frozen_string_literal: true

require 'rails_helper'

RSpec.describe User::Finance::SavingContributionsController, type: :controller do
  let(:user) { create(:user, :confirmed) }
  let(:account) do
    user.finance_accounts.create!(
      name: 'Savings Acc',
      account_type: :bank,
      currency: 'IDR',
      status: :active
    )
  end
  let(:saving) do
    user.finance_savings.create!(
      name: 'Car Fund',
      account: account,
      target_amount_cents: 100_000_000_00,
      current_amount_cents: 20_000_000_00,
      target_date: 2.years.from_now,
      status: :active
    )
  end

  before do
    sign_in user
  end

  describe 'POST #create' do
    it 'creates a contribution for the saving goal' do
      params = {
        saving_id: saving.id,
        finance_saving_contribution: {
          amount: '5000000',
          contributed_at: Date.current,
          notes: 'Monthly Deposit'
        }
      }
      expect do
        post :create, params: params
      end.to change(saving.saving_contributions, :count).by(1)
      expect(response).to redirect_to(user_finance_saving_path(saving))
    end
  end
end
