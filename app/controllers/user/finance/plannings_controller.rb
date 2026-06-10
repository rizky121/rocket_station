# frozen_string_literal: true

class User::Finance::PlanningsController < User::Finance::BaseController
  before_action :set_planning, only: %i[show edit update destroy]

  def index
    @plannings = current_user.finance_plannings
  end

  def show; end

  def new
    @planning = current_user.finance_plannings.build(starts_at: Date.current.beginning_of_month, ends_at: Date.current.end_of_month)
  end

  def edit; end

  def create
    @planning = current_user.finance_plannings.build(planning_params)

    if @planning.save
      redirect_to user_finance_plannings_path, notice: 'Planning was successfully created.'
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    if @planning.update(planning_params)
      redirect_to user_finance_plannings_path, notice: 'Planning was successfully updated.'
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @planning.destroy
    redirect_to user_finance_plannings_path, notice: 'Planning was successfully destroyed.'
  end

  private

  def set_planning
    @planning = current_user.finance_plannings.find(params[:id])
  end

  def planning_params
    params.require(:finance_planning).permit(:name, :record_type, :income_category, :expense_category, :period_type, :starts_at, :ends_at, :planned_amount, :notes, :status)
  end
end
