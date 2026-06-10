# frozen_string_literal: true

class User::Finance::DashboardsController < User::Finance::BaseController
  def index
    @selected_month = parse_selected_month
    month_start = @selected_month.beginning_of_month
    month_end   = @selected_month.end_of_month

    # Period-scoped records
    period_records = current_user.finance_records
                                 .where(recorded_at: month_start..month_end)

    income_cents  = period_records.income.sum(:amount_cents).to_i
    expense_cents = period_records.expense.sum(:amount_cents).to_i
    net_cents     = income_cents - expense_cents

    @total_income  = Money.new(income_cents,  'IDR')
    @total_expense = Money.new(expense_cents, 'IDR')
    @net_balance   = Money.new(net_cents,     'IDR')

    # Expense-to-income ratio for progress bar (capped at 100)
    @expense_ratio = income_cents.positive? ? [(expense_cents * 100.0 / income_cents).round, 100].min : 0

    # Net ratio as % of income retained
    @net_ratio = income_cents.positive? ? [(net_cents * 100.0 / income_cents).round, 100].min : 0

    # Expense breakdown by category (top 6)
    raw = period_records.expense.group(:expense_category).sum(:amount_cents)
    @expense_by_category = raw.sort_by { |_, v| -v.to_i }.first(6).map do |cat, cents|
      {
        label:   cat.to_s.titleize,
        amount:  Money.new(cents.to_i, 'IDR'),
        percent: expense_cents.positive? ? [(cents.to_i * 100.0 / expense_cents).round, 100].min : 0
      }
    end

    # Accounts sidebar
    @accounts = current_user.finance_accounts.active.order(name: :asc).includes(:records).limit(6)

    # Planning compliance for current active plannings this month
    @planning_compliance = current_user.finance_plannings
                                       .active
                                       .where('starts_at <= ? AND ends_at >= ?', month_end, month_start)
                                       .limit(4)
                                       .map do |planning|
      actual_cents = period_records.expense
                                   .where(expense_category: planning.expense_category)
                                   .sum(:amount_cents).to_i
      planned_cents = planning.planned_amount_cents.to_i
      progress = planned_cents.positive? ? [(actual_cents * 100.0 / planned_cents).round, 100].min : 0
      {
        name:          planning.name,
        planned:       Money.new(planned_cents, 'IDR'),
        actual:        Money.new(actual_cents,  'IDR'),
        progress:      progress,
        over_budget:   actual_cents > planned_cents
      }
    end
  end

  private

  def parse_selected_month
    if params[:month].present?
      Date.strptime(params[:month], '%Y-%m').beginning_of_month
    else
      Date.current.beginning_of_month
    end
  rescue ArgumentError
    Date.current.beginning_of_month
  end
end
