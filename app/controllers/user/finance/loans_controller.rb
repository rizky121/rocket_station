# frozen_string_literal: true

class User::Finance::LoansController < User::Finance::BaseController
  before_action :set_loan, only: %i[show edit update destroy]

  def index
    @q = current_user.finance_loans.ransack(params[:q])
    @loans = @q.result.order(created_at: :desc)
    @active_loans = @loans.where(status: :active)

    debt_data = Finance::DebtPositionService.call(@active_loans)
    @total_borrowed_outstanding = debt_data[:total_borrowed_outstanding]
    @total_lent_outstanding = debt_data[:total_lent_outstanding]
    @net_debt_position = debt_data[:net_debt_position]

    @has_active_filters = active_filters_present?
  end

  def show
    @payments = @loan.loan_payments.order(paid_at: :desc)
    @new_payment = @loan.loan_payments.build(paid_at: Date.current, payment_type: :combined)
  end

  def new
    @loan = current_user.finance_loans.build(
      loan_direction: :received,
      status: :active,
      disbursed_at: Date.current,
      interest_type: :none
    )
  end

  def edit; end

  def create
    @loan = current_user.finance_loans.build(loan_params)

    if @loan.save
      redirect_to user_finance_loans_path, notice: 'Loan record was successfully created.'
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    if @loan.update(loan_params)
      redirect_to user_finance_loans_path, notice: 'Loan record was successfully updated.'
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @loan.destroy
    redirect_to user_finance_loans_path, notice: 'Loan record was successfully removed.'
  end

  private

  def set_loan
    @loan = current_user.finance_loans.find(params[:id])
  end

  def active_filters_present?
    params[:q].present? && params[:q].values.any?(&:present?)
  end

  def loan_params
    params.require(:finance_loan).permit(
      :loan_direction, :counterparty_name, :counterparty_user_id,
      :principal_amount, :interest_rate, :interest_type,
      :disbursed_at, :due_at, :total_paid, :notes, :status,
      :documents
    )
  end
end
