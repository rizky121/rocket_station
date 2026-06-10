# frozen_string_literal: true

class User::Finance::ReportsController < User::Finance::BaseController
  def index
    # For now, just render a static view that we'll build out
    @period = params[:period] || 'monthly'
    @date = params[:date] ? Date.parse(params[:date]) : Date.current

    @total_income = current_user.finance_records.income.sum(:amount_cents)
    @total_expense = current_user.finance_records.expense.sum(:amount_cents)
    @net_balance = @total_income - @total_expense
  end
end
