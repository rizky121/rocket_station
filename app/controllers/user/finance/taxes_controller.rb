# frozen_string_literal: true

class User::Finance::TaxesController < User::Finance::BaseController
  before_action :set_tax, only: %i[show edit update destroy]

  def index
    @taxes = current_user.finance_taxes.order(tax_year: :desc, created_at: :desc)
  end

  def show; end

  def new
    @tax = current_user.finance_taxes.build(tax_year: Date.current.year)
  end

  def edit; end

  def create
    @tax = current_user.finance_taxes.build(tax_params)

    if @tax.save
      redirect_to user_finance_taxes_path, notice: 'Tax record was successfully created.'
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    if @tax.update(tax_params)
      redirect_to user_finance_taxes_path, notice: 'Tax record was successfully updated.'
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @tax.destroy
    redirect_to user_finance_taxes_path, notice: 'Tax record was successfully removed.'
  end

  private

  def set_tax
    @tax = current_user.finance_taxes.find(params[:id])
  end

  def tax_params
    params.require(:finance_tax).permit(
      :tax_year, :tax_type, :gross_income, :deductions,
      :tax_amount, :tax_paid, :refund_amount, :filed_at,
      :paid_at, :notes, :status
    )
  end
end
