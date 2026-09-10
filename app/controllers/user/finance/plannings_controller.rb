# frozen_string_literal: true

class User::Finance::PlanningsController < User::Finance::BaseController
  NEEDS_CATEGORIES = %i[
    food_beverage housing utilities transportation healthcare
    insurance_premium loan_payment tax_payment
  ].freeze

  WANTS_CATEGORIES = %i[
    entertainment shopping clothing travel subscription
    personal_care education charity other_expense
  ].freeze

  before_action :set_planning, only: %i[show edit update destroy]

  def index
    @q = current_user.finance_plannings.ransack(params[:q])
    @plannings = @q.result.order(starts_at: :desc, created_at: :desc)
    @active_plannings = @plannings.where(status: %i[active draft])

    load_summary_totals
    load_50_30_20_budgets
  end

  def starter_kit
    Finance::StarterKitService.generate_for(current_user)
    redirect_to user_finance_plannings_path,
                notice: '✨ Starter Kit applied! Standard budget envelopes have been generated.'
  end

  def show
    @records = load_planning_records
    @actual_amount = @planning.actual_amount
    @planned_amount = @planning.planned_amount || Money.new(0)
    @progress_percentage = @planning.progress_percentage
    calculate_variance
  end

  def new
    @planning = current_user.finance_plannings.build(
      record_type: :expense,
      period_type: :monthly,
      status: :active,
      starts_at: Date.current.beginning_of_month,
      ends_at: Date.current.end_of_month
    )
  end

  def edit; end

  def create
    @planning = current_user.finance_plannings.build(planning_params)

    if @planning.save
      redirect_to user_finance_plannings_path, notice: 'Financial budget plan was successfully created.'
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    if @planning.update(planning_params)
      redirect_to user_finance_plannings_path, notice: 'Financial budget plan was successfully updated.'
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @planning.destroy
    redirect_to user_finance_plannings_path, notice: 'Financial budget plan was successfully removed.'
  end

  private

  def set_planning
    @planning = current_user.finance_plannings.find(params[:id])
  end

  def calculate_variance
    diff = @actual_amount.cents - @planned_amount.cents
    @is_over = @planning.expense? && diff.positive?
    @over_amount = Money.new([diff, 0].max)
    @remaining_amount = Money.new([-diff, 0].max)
  end

  def load_summary_totals
    @expense_plannings = @active_plannings.where(record_type: :expense)
    @income_plannings = @active_plannings.where(record_type: :income)
    @total_budgeted = Money.new(@expense_plannings.sum(:planned_amount_cents))
    @total_spent = Money.new(@expense_plannings.sum { |p| p.actual_amount.cents })
    @remaining_budget = Money.new([@total_budgeted.cents - @total_spent.cents, 0].max)
    @overall_budget_percentage = calculate_budget_percentage
  end

  def calculate_budget_percentage
    @total_budgeted.cents.positive? ? ((@total_spent.cents.to_f / @total_budgeted.cents) * 100).round(1) : 0
  end

  def load_50_30_20_budgets
    expense_plans = @active_plannings.where(record_type: :expense)
    income_plans = @active_plannings.where(record_type: :income)

    @needs_budget = Money.new(expense_plans.where(expense_category: NEEDS_CATEGORIES).sum(:planned_amount_cents))
    @wants_budget = Money.new(expense_plans.where(expense_category: WANTS_CATEGORIES).sum(:planned_amount_cents))
    @income_budget = Money.new(income_plans.sum(:planned_amount_cents))
  end

  def load_planning_records
    records = current_user.finance_records.where(record_type: @planning.record_type)
    records = records.where(income_category: @planning.income_category) if @planning.income?
    records = records.where(expense_category: @planning.expense_category) if @planning.expense?
    records.where(recorded_at: @planning.starts_at..@planning.ends_at).order(recorded_at: :desc)
  end

  def planning_params
    params.require(:finance_planning).permit(
      :name, :record_type, :income_category, :expense_category,
      :period_type, :starts_at, :ends_at, :planned_amount, :notes, :status
    )
  end
end
