# frozen_string_literal: true

class User::Finance::TaxesController < User::Finance::BaseController
  before_action :set_tax, only: %i[show edit update destroy file pay refund]

  def index
    @available_years = load_available_years
    @selected_year = params[:year].present? ? params[:year].to_i : nil

    @taxes = load_filtered_taxes
    load_tax_financial_aggregates
    @has_active_filters = active_filters_present?
  end

  def show
    @tax_outstanding_cents = @tax.tax_amount.cents - @tax.tax_paid.cents
  end

  def new
    @tax = current_user.finance_taxes.build(
      tax_year: Date.current.year,
      tax_type: :income_tax,
      status: :draft,
      due_at: Date.new(Date.current.year, 3, 31)
    )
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

  def file
    @tax.file! if @tax.may_file?
    redirect_to user_finance_taxes_path, notice: 'Tax filing status updated to Filed & Verified.'
  end

  def pay
    @tax.pay! if @tax.may_pay?
    redirect_to user_finance_taxes_path, notice: 'Tax record marked as Paid.'
  end

  def refund
    @tax.refund! if @tax.may_refund?
    redirect_to user_finance_taxes_path, notice: 'Tax refund status updated.'
  end

  private

  def set_tax
    @tax = current_user.finance_taxes.find(params[:id])
  end

  def active_filters_present?
    params[:q].present? && params[:q].values.any?(&:present?)
  end

  def load_available_years
    years = current_user.finance_taxes.pluck(:tax_year).compact.uniq.sort.reverse
    years.empty? ? [Date.current.year, Date.current.year - 1] : years
  end

  def load_filtered_taxes
    @q = current_user.finance_taxes.ransack(params[:q])
    base_scope = @q.result
    base_scope = base_scope.where(tax_year: @selected_year) if @selected_year.present?
    base_scope.order(tax_year: :desc, created_at: :desc)
  end

  def load_tax_financial_aggregates
    gross_cents = @taxes.sum(:gross_income_cents)
    deductions_cents = @taxes.sum(:deductions_cents)

    @gross_income = Money.new(gross_cents)
    @deductions = Money.new(deductions_cents)
    @taxable_income = Money.new([gross_cents - deductions_cents, 0].max)

    load_tax_payment_metrics
  end

  def load_tax_payment_metrics
    tax_due_cents = @taxes.sum(:tax_amount_cents)
    tax_paid_cents = @taxes.sum(:tax_paid_cents)

    @total_tax_due = Money.new(tax_due_cents)
    @total_tax_paid = Money.new(tax_paid_cents)
    @total_refund = Money.new(@taxes.sum(:refund_amount_cents))
    @net_tax_diff_cents = tax_due_cents - tax_paid_cents
    @filed_or_paid_count = @taxes.count { |t| %w[filed paid].include?(t.status.to_s) }
    @total_taxes_count = @taxes.size
  end

  def tax_params
    params.require(:finance_tax).permit(
      :tax_year, :tax_type, :gross_income, :deductions,
      :taxable_income, :tax_rate, :tax_amount, :tax_paid,
      :refund_amount, :filed_at, :due_at,
      :notes, :status, :documents
    )
  end
end
