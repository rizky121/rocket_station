# frozen_string_literal: true

require 'rails_helper'

RSpec.describe User::Finance::InsurancesController, type: :controller do
  let(:user) { create(:user, :confirmed) }
  let!(:insurance) do
    user.finance_insurances.create!(
      name: 'Health Shield',
      provider: 'Allianz',
      insurance_type: :health,
      coverage_amount_cents: 500_000_000_00,
      premium_amount_cents: 1_500_000_00,
      premium_period: :monthly,
      starts_at: Date.current,
      status: :active
    )
  end

  before do
    sign_in user
  end

  describe 'GET #index' do
    it 'renders index successfully' do
      get :index
      expect(response).to be_successful
    end
  end

  describe 'GET #show' do
    it 'renders show template' do
      get :show, params: { id: insurance.id }
      expect(response).to be_successful
    end
  end

  describe 'POST #create' do
    it 'creates an insurance policy' do
      params = {
        finance_insurance: {
          name: 'Critical Illness',
          provider: 'Prudential',
          insurance_type: 'health',
          coverage_amount: '300000000',
          premium_amount: '800000',
          premium_period: 'monthly',
          starts_at: Date.current,
          status: 'active'
        }
      }
      expect do
        post :create, params: params
      end.to change(user.finance_insurances, :count).by(1)
      expect(response).to redirect_to(user_finance_insurances_path)
    end
  end
end
