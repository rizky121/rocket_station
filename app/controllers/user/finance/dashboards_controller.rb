# frozen_string_literal: true

class User::Finance::DashboardsController < User::Finance::BaseController
  def index
    @selected_month = parse_selected_month
    data = Finance::DashboardAggregationService.call(user: current_user, selected_month: @selected_month)

    @total_income = data[:total_income]
    @total_expense = data[:total_expense]
    @net_balance = data[:net_balance]
    @expense_ratio = data[:expense_ratio]
    @net_ratio = data[:net_ratio]
    @income_by_category = data[:income_by_category]
    @expense_by_category = data[:expense_by_category]
    @accounts = data[:accounts]
    @investments = data[:investments]
    @total_investment_value = data[:total_investment_value]
    @loans = data[:loans]
    @total_loan_outstanding = data[:total_loan_outstanding]
    @planning_compliance = data[:planning_compliance]
    @upcoming_reminders = data[:upcoming_reminders]
    @mastery_progress = data[:mastery_progress]

    load_meta_navigation
  end

  def toggle_masking
    session[:finance_mask_amounts] = !session[:finance_mask_amounts]
    respond_to do |format|
      format.json { render json: { masked: session[:finance_mask_amounts] } }
      format.html { redirect_back(fallback_location: user_finance_root_path) }
    end
  end

  private

  def parse_selected_month
    return Date.current.beginning_of_month if params[:month].blank?

    month = Date.strptime(params[:month], '%Y-%m').beginning_of_month
    [month, Date.current.beginning_of_month].min
  rescue ArgumentError
    Date.current.beginning_of_month
  end

  def load_meta_navigation
    @prev_month = @selected_month - 1.month
    @next_month = @selected_month + 1.month
    @is_current_month = @selected_month == Date.current.beginning_of_month
    start_str = @selected_month.strftime('%Y-%m-01')
    end_str = @selected_month.end_of_month.strftime('%Y-%m-%d')
    @month_date_range = "#{start_str} to #{end_str}"
  end
end
