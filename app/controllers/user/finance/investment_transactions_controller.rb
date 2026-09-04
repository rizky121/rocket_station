# frozen_string_literal: true

class User::Finance::InvestmentTransactionsController < User::Finance::BaseController
  before_action :set_investment

  def new
    @transaction = @investment.investment_transactions.build(transacted_at: Date.current)
  end

  def create
    @transaction = @investment.investment_transactions.build(transaction_params)

    if @transaction.save
      redirect_to user_finance_investment_path(@investment), notice: 'Transaction was successfully recorded.'
    else
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    @transaction = @investment.investment_transactions.find(params[:id])
    @transaction.destroy
    redirect_to user_finance_investment_path(@investment), notice: 'Transaction was successfully removed.'
  end

  private

  def set_investment
    @investment = current_user.finance_investments.find(params[:investment_id])
  end

  def transaction_params
    params.require(:finance_investment_transaction).permit(:transaction_type, :amount, :quantity, :price_per_unit,
                                                           :transacted_at, :notes)
  end
end
