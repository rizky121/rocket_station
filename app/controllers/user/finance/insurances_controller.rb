# frozen_string_literal: true

class User::Finance::InsurancesController < User::Finance::BaseController
  before_action :set_insurance, only: %i[show edit update destroy]

  def index
    @insurances = current_user.finance_insurances.active
  end

  def show; end

  def new
    @insurance = current_user.finance_insurances.build(starts_at: Date.current)
  end

  def edit; end

  def create
    @insurance = current_user.finance_insurances.build(insurance_params)

    if @insurance.save
      redirect_to user_finance_insurances_path, notice: 'Insurance was successfully created.'
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    if @insurance.update(insurance_params)
      redirect_to user_finance_insurances_path, notice: 'Insurance was successfully updated.'
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @insurance.destroy
    redirect_to user_finance_insurances_path, notice: 'Insurance was successfully destroyed.'
  end

  private

  def set_insurance
    @insurance = current_user.finance_insurances.find(params[:id])
  end

  def insurance_params
    params.require(:finance_insurance).permit(
      :name, :provider, :policy_number, :insurance_type,
      :coverage_amount, :premium_amount, :premium_period,
      :starts_at, :ends_at, :next_payment_at, :beneficiary, :notes, :status
    )
  end
end
