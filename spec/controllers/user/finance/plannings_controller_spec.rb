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
    it 'renders index with success and handles search filters' do
      get :index, params: { q: { name_cont: 'Groceries' } }
      expect(response).to be_successful
    end
  end

  describe 'POST #starter_kit' do
    it 'generates starter kit and redirects' do
      post :starter_kit
      expect(response).to redirect_to(user_finance_plannings_path)
      expect(flash[:notice]).to include('Starter Kit applied')
    end
  end

  describe 'GET #show' do
    it 'renders show template' do
      get :show, params: { id: planning.id }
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
      get :edit, params: { id: planning.id }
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

    it 'renders new with unprocessable_entity on failure' do
      post :create, params: { finance_planning: { name: '' } }
      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe 'PATCH #update' do
    it 'updates the planning' do
      patch :update, params: { id: planning.id, finance_planning: { name: 'Food & Groceries' } }
      expect(response).to redirect_to(user_finance_plannings_path)
      expect(planning.reload.name).to eq('Food & Groceries')
    end

    it 'renders edit with unprocessable_entity on invalid params' do
      patch :update, params: { id: planning.id, finance_planning: { name: '' } }
      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe 'DELETE #destroy' do
    it 'destroys the planning and redirects' do
      expect do
        delete :destroy, params: { id: planning.id }
      end.to change(user.finance_plannings, :count).by(-1)
      expect(response).to redirect_to(user_finance_plannings_path)
    end
  end
end
