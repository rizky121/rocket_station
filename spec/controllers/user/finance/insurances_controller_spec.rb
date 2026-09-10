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
    it 'renders index successfully and handles search filters' do
      get :index, params: { q: { name_cont: 'Health' } }
      expect(response).to be_successful
    end
  end

  describe 'GET #show' do
    it 'renders show template' do
      get :show, params: { id: insurance.id }
      expect(response).to be_successful
    end
  end

  describe 'GET #new' do
    it 'renders new template' do
      get :new
      expect(response).to be_successful
    end
  end

  describe 'GET #edit' do
    it 'renders edit template' do
      get :edit, params: { id: insurance.id }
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

    it 'renders new with unprocessable_entity on failure' do
      post :create, params: { finance_insurance: { name: '' } }
      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe 'PATCH #update' do
    it 'updates the insurance policy' do
      patch :update, params: { id: insurance.id, finance_insurance: { name: 'Health Shield Plus' } }
      expect(response).to redirect_to(user_finance_insurances_path)
      expect(insurance.reload.name).to eq('Health Shield Plus')
    end

    it 'renders edit with unprocessable_entity on invalid params' do
      patch :update, params: { id: insurance.id, finance_insurance: { name: '' } }
      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe 'DELETE #destroy' do
    it 'destroys the insurance and redirects' do
      expect do
        delete :destroy, params: { id: insurance.id }
      end.to change(user.finance_insurances, :count).by(-1)
      expect(response).to redirect_to(user_finance_insurances_path)
    end
  end
end
