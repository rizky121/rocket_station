# frozen_string_literal: true

require 'rails_helper'

RSpec.describe User::Finance::TaxesController, type: :controller do
  let(:user) { create(:user, :confirmed) }
  let!(:tax) do
    user.finance_taxes.create!(
      tax_year: 2026,
      tax_type: :income_tax,
      gross_income_cents: 120_000_000_00,
      deductions_cents: 54_000_000_00,
      taxable_income_cents: 66_000_000_00,
      tax_amount_cents: 3_300_000_00,
      tax_paid_cents: 3_300_000_00,
      status: :filed
    )
  end

  before do
    sign_in user
  end

  describe 'GET #index' do
    it 'renders index successfully and filters by year' do
      get :index, params: { year: 2026, q: { tax_type_eq: 0 } }
      expect(response).to be_successful
    end
  end

  describe 'GET #show' do
    it 'renders show template' do
      get :show, params: { id: tax.id }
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
      get :edit, params: { id: tax.id }
      expect(response).to be_successful
    end
  end

  describe 'POST #create' do
    it 'creates a tax record' do
      params = {
        finance_tax: {
          tax_year: 2025,
          tax_type: 'income_tax',
          gross_income: '100000000',
          deductions: '54000000',
          tax_amount: '2300000',
          status: 'draft'
        }
      }
      expect do
        post :create, params: params
      end.to change(user.finance_taxes, :count).by(1)
      expect(response).to redirect_to(user_finance_taxes_path)
    end

    it 'renders new with unprocessable_entity on invalid params' do
      post :create, params: { finance_tax: { tax_year: '' } }
      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe 'PATCH #update' do
    it 'updates the tax record' do
      patch :update, params: { id: tax.id, finance_tax: { notes: 'Updated notes' } }
      expect(response).to redirect_to(user_finance_taxes_path)
      expect(tax.reload.notes).to eq('Updated notes')
    end

    it 'renders edit with unprocessable_entity on update failure' do
      patch :update, params: { id: tax.id, finance_tax: { tax_year: '' } }
      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe 'DELETE #destroy' do
    it 'destroys the tax record and redirects' do
      expect do
        delete :destroy, params: { id: tax.id }
      end.to change(user.finance_taxes, :count).by(-1)
      expect(response).to redirect_to(user_finance_taxes_path)
    end
  end

  describe 'POST #file, #pay, #refund' do
    let(:draft_tax) { create(:finance_tax, user: user, status: :draft) }

    it 'transitions tax through file, pay, and refund' do
      post :file, params: { id: draft_tax.id }
      expect(response).to redirect_to(user_finance_taxes_path)
      expect(draft_tax.reload.status).to eq('filed')

      post :pay, params: { id: draft_tax.id }
      expect(response).to redirect_to(user_finance_taxes_path)
      expect(draft_tax.reload.status).to eq('paid')

      post :refund, params: { id: draft_tax.id }
      expect(response).to redirect_to(user_finance_taxes_path)
      expect(draft_tax.reload.status).to eq('refunded')
    end
  end
end
