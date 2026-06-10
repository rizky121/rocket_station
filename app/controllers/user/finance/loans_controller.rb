# frozen_string_literal: true

class User::Finance::LoansController < User::Finance::BaseController
  before_action :set_loan, only: %i[show edit update destroy]

  def index
    @loans = current_user.finance_loans
  end

  def show
    @payments = @loan.loan_payments.order(paid_at: :desc)
  end

  def new
    @loan = current_user.finance_loans.build
  end

  def edit; end

  def create
    @loan = current_user.finance_loans.build(loan_params)

    if @loan.save
      redirect_to user_finance_loans_path, notice: 'Loan was successfully created.'
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    if @loan.update(loan_params)
      redirect_to user_finance_loans_path, notice: 'Loan was successfully updated.'
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @loan.destroy
    redirect_to user_finance_loans_path, notice: 'Loan was successfully destroyed.'
  end

  private

  def set_loan
    @loan = current_user.finance_loans.find(params[:id])
  end

  def loan_params
    params.require(:finance_loan).permit(
      :loan_direction, :counterparty_name, :counterparty_user_id,
      :principal_amount, :interest_rate, :interest_type,
      :disbursed_at, :due_at, :total_paid, :notes, :status
    )
  end
end
