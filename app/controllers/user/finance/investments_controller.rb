# frozen_string_literal: true

class User::Finance::InvestmentsController < User::Finance::BaseController
  before_action :set_investment, only: %i[show edit update destroy]

  def index
    @investments = current_user.finance_investments.active
  end

  def show
    @transactions = @investment.investment_transactions.order(transacted_at: :desc)
  end

  def new
    @investment = current_user.finance_investments.build(started_at: Date.current)
  end

  def edit; end

  def create
    @investment = current_user.finance_investments.build(investment_params)

    if @investment.save
      redirect_to user_finance_investments_path, notice: 'Investment was successfully created.'
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    if @investment.update(investment_params)
      redirect_to user_finance_investments_path, notice: 'Investment was successfully updated.'
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @investment.destroy
    redirect_to user_finance_investments_path, notice: 'Investment was successfully destroyed.'
  end

  private

  def set_investment
    @investment = current_user.finance_investments.find(params[:id])
  end

  def investment_params
    params.require(:finance_investment).permit(:name, :investment_type, :platform, :initial_amount, :current_value, :quantity, :average_price, :started_at, :notes, :status)
  end
end
