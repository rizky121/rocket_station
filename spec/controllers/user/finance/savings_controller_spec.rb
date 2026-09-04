# frozen_string_literal: true

require 'rails_helper'

RSpec.describe User::Finance::SavingsController, type: :controller do
  let(:user) { create(:user, :confirmed) }
  let(:account) do
    user.finance_accounts.create!(
      name: 'Savings Acc',
      account_type: :bank,
      currency: 'IDR',
      status: :active
    )
  end
  let!(:saving) do
    user.finance_savings.create!(
      name: 'Japan Vacation',
      account: account,
      target_amount_cents: 30_000_000_00,
      current_amount_cents: 10_000_000_00,
      target_date: 1.year.from_now,
      status: :active
    )
  end

  before do
    sign_in user
  end

  describe 'GET #index' do
    it 'renders index with success' do
      get :index
      expect(response).to be_successful
    end
  end

  describe 'GET #show' do
    it 'renders show template' do
      get :show, params: { id: saving.id }
      expect(response).to be_successful
    end
  end

  describe 'POST #create' do
    it 'creates a saving goal and redirects' do
      params = {
        finance_saving: {
          name: 'New Laptop',
          account_id: account.id,
          target_amount: '20000000',
          target_date: 6.months.from_now,
          status: 'active'
        }
      }
      expect do
        post :create, params: params
      end.to change(user.finance_savings, :count).by(1)
      expect(response).to redirect_to(user_finance_savings_path)
    end
  end
end
