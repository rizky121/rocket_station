# frozen_string_literal: true

class User::Finance::SavingsController < User::Finance::BaseController
  before_action :set_saving, only: %i[show edit update destroy]

  def index
    @savings = current_user.finance_savings.active
  end

  def show
    @contributions = @saving.saving_contributions.order(contributed_at: :desc)
  end

  def new
    @saving = current_user.finance_savings.build
  end

  def edit; end

  def create
    @saving = current_user.finance_savings.build(saving_params)

    if @saving.save
      redirect_to user_finance_savings_path, notice: 'Saving goal was successfully created.'
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    if @saving.update(saving_params)
      redirect_to user_finance_savings_path, notice: 'Saving goal was successfully updated.'
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @saving.destroy
    redirect_to user_finance_savings_path, notice: 'Saving goal was successfully destroyed.'
  end

  private

  def set_saving
    @saving = current_user.finance_savings.find(params[:id])
  end

  def saving_params
    params.require(:finance_saving).permit(:name, :target_amount, :current_amount, :target_date, :account_id, :notes, :icon, :color, :status)
  end
end
