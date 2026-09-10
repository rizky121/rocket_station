# frozen_string_literal: true

class User::Finance::SavingsController < User::Finance::BaseController
  before_action :set_saving, only: %i[show edit update destroy pause resume complete]
  before_action :set_accounts, only: %i[new edit create update]

  def index
    @q = current_user.finance_savings.ransack(params[:q])
    @savings = @q.result.order(created_at: :desc)
    @active_savings = @savings.where(status: :active)

    load_progress_totals
  end

  def show
    @contributions = @saving.saving_contributions.order(contributed_at: :desc)
    @new_contribution = @saving.saving_contributions.build(contributed_at: Date.current)
  end

  def new
    @saving = current_user.finance_savings.build(
      status: :active,
      target_date: 1.year.from_now.to_date
    )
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
    redirect_to user_finance_savings_path, notice: 'Saving goal was successfully removed.'
  end

  def pause
    @saving.pause! if @saving.may_pause?
    redirect_to user_finance_saving_path(@saving), notice: 'Saving goal has been paused.'
  end

  def resume
    @saving.resume! if @saving.may_resume?
    redirect_to user_finance_saving_path(@saving), notice: 'Saving goal has been resumed.'
  end

  def complete
    @saving.complete! if @saving.may_complete?
    redirect_to user_finance_saving_path(@saving), notice: 'Saving goal marked as completed! 🎉'
  end

  private

  def set_saving
    @saving = current_user.finance_savings.find(params[:id])
  end

  def set_accounts
    @accounts = current_user.finance_accounts
  end

  def load_progress_totals
    accumulated_cents = @savings.sum(:current_amount_cents)
    target_cents = @savings.sum(:target_amount_cents)

    @total_accumulated = Money.new(accumulated_cents)
    @total_target = Money.new(target_cents)
    @overall_progress = target_cents.positive? ? (accumulated_cents.to_f / target_cents * 100).round(1) : 0
  end

  def saving_params
    params.require(:finance_saving).permit(
      :name, :target_amount, :current_amount, :target_date,
      :account_id, :notes, :icon, :color, :status
    )
  end
end
