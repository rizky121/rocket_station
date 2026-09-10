# frozen_string_literal: true

class User::Finance::LoanPaymentsController < User::Finance::BaseController
  before_action :set_loan

  def new
    @payment = @loan.loan_payments.build(paid_at: Date.current)
  end

  def create
    @payment = @loan.loan_payments.build(payment_params)

    if @payment.save
      redirect_to user_finance_loan_path(@loan), notice: 'Payment was successfully added.'
    else
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    @payment = @loan.loan_payments.find(params[:id])
    @payment.destroy
    redirect_to user_finance_loan_path(@loan), notice: 'Payment was successfully removed.'
  end

  private

  def set_loan
    @loan = current_user.finance_loans.find(params[:loan_id])
  end

  def payment_params
    params.require(:finance_loan_payment).permit(:amount, :paid_at, :payment_type, :notes)
  end
end
