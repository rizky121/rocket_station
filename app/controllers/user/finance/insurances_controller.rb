# frozen_string_literal: true

class User::Finance::InsurancesController < User::Finance::BaseController
  before_action :set_insurance, only: %i[show edit update destroy]

  def index
    @q = current_user.finance_insurances.ransack(params[:q])
    @insurances = @q.result.order(created_at: :desc)
    @active_insurances = @insurances.where(status: :active)

    hlv_data = Finance::HlvCalculatorService.call(user: current_user, active_insurances: @active_insurances)
    @total_coverage = hlv_data[:total_coverage]
    @total_annual_premium = hlv_data[:total_annual_premium]
    @upcoming_renewals = hlv_data[:upcoming_renewals]
    @annual_expense_baseline = hlv_data[:annual_expense_baseline]
    @recommended_10x_coverage = hlv_data[:recommended_10x_coverage]
    @coverage_multiple = hlv_data[:coverage_multiple]
    @is_adequate_coverage = hlv_data[:is_adequate_coverage]

    @has_active_filters = active_filters_present?
  end

  def show; end

  def new
    @insurance = current_user.finance_insurances.build(
      starts_at: Date.current,
      premium_period: :monthly,
      insurance_type: :health,
      status: :active
    )
  end

  def edit; end

  def create
    @insurance = current_user.finance_insurances.build(insurance_params)

    if @insurance.save
      redirect_to user_finance_insurances_path, notice: 'Insurance policy was successfully created.'
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    if @insurance.update(insurance_params)
      redirect_to user_finance_insurances_path, notice: 'Insurance policy was successfully updated.'
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @insurance.destroy
    redirect_to user_finance_insurances_path, notice: 'Insurance policy was successfully removed.'
  end

  private

  def set_insurance
    @insurance = current_user.finance_insurances.find(params[:id])
  end

  def active_filters_present?
    params[:q].present? && params[:q].values.any?(&:present?)
  end

  def insurance_params
    params.require(:finance_insurance).permit(
      :name, :provider, :policy_number, :insurance_type,
      :coverage_amount, :premium_amount, :premium_period,
      :starts_at, :ends_at, :next_payment_at, :beneficiary, :notes, :status,
      :documents
    )
  end
end
