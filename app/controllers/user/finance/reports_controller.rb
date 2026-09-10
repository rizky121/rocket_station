# frozen_string_literal: true

class User::Finance::ReportsController < User::Finance::BaseController
  def index
    @period = params[:period].presence || 'monthly'
    @ref_date = parse_reference_date
    @start_date, @end_date, @period_label = Finance::ReportAggregationService.period_bounds(@period, @ref_date)

    scoped_records = current_user.finance_records.where(recorded_at: @start_date..@end_date)
    @income_records = scoped_records.income
    @expense_records = scoped_records.expense

    financials = Finance::ReportAggregationService.period_financials(scoped_records)
    @total_income = financials[:total_income]
    @total_expense = financials[:total_expense]
    @net_balance = financials[:net_balance]
    @savings_rate = financials[:savings_rate]
    @income_by_category = financials[:income_by_category]
    @expense_by_category = financials[:expense_by_category]

    snapshot = Finance::ReportAggregationService.balance_sheet_snapshot(current_user)
    @total_savings_contributed = snapshot[:total_savings_contributed]
    @total_investment_valuation = snapshot[:total_investment_valuation]
    @investment_return_cents = snapshot[:investment_return_cents]
    @investment_return_pct = snapshot[:investment_return_pct]
    @total_debt_outstanding = snapshot[:total_debt_outstanding]
    @total_receivables_outstanding = snapshot[:total_receivables_outstanding]

    compliance = Finance::ReportAggregationService.budget_compliance(current_user)
    @plannings_on_track = compliance[:on_track]
    @plannings_over_budget = compliance[:over_budget]

    respond_to do |format|
      format.html
      format.csv do
        send_data Finance::CsvExportService.reports_csv(scoped_records),
                  filename: "Financial_Report_#{@period}_#{@ref_date.strftime('%Y%m%d')}.csv"
      end
    end
  end

  private

  def parse_reference_date
    params[:date].present? ? Date.parse(params[:date]) : Date.current
  rescue StandardError
    Date.current
  end
end
