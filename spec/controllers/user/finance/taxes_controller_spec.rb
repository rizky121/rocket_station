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
    it 'renders index successfully' do
      get :index
      expect(response).to be_successful
    end
  end

  describe 'GET #show' do
    it 'renders show template' do
      get :show, params: { id: tax.id }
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
  end
end
