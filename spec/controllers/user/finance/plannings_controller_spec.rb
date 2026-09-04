# frozen_string_literal: true

require 'rails_helper'

RSpec.describe User::Finance::PlanningsController, type: :controller do
  let(:user) { create(:user, :confirmed) }
  let!(:planning) do
    user.finance_plannings.create!(
      name: 'Groceries Envelope',
      record_type: :expense,
      expense_category: :food_beverage,
      planned_amount_cents: 2_000_000_00,
      starts_at: Date.current.beginning_of_month,
      ends_at: Date.current.end_of_month,
      period_type: :monthly,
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
      get :show, params: { id: planning.id }
      expect(response).to be_successful
    end
  end

  describe 'POST #create' do
    it 'creates a planning and redirects' do
      params = {
        finance_planning: {
          name: 'Transport Budget',
          record_type: 'expense',
          expense_category: 'transportation',
          planned_amount: '1000000',
          starts_at: Date.current.beginning_of_month,
          ends_at: Date.current.end_of_month,
          period_type: 'monthly',
          status: 'active'
        }
      }
      expect do
        post :create, params: params
      end.to change(user.finance_plannings, :count).by(1)
      expect(response).to redirect_to(user_finance_plannings_path)
    end
  end
end
