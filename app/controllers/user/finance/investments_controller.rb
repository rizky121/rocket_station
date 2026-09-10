# frozen_string_literal: true

class User::Finance::InvestmentsController < User::Finance::BaseController
  before_action :set_investment, only: %i[show edit update destroy]

  def index
    @q = current_user.finance_investments.ransack(params[:q])
    @investments = @q.result.order(created_at: :desc)
    @active_investments = @investments.where(status: :active)

    valuation = Finance::PortfolioValuationService.call(@active_investments)
    @total_invested = valuation[:total_invested]
    @total_current_value = valuation[:total_current_value]
    @total_gain_loss = valuation[:total_gain_loss]
    @total_gain_loss_percentage = valuation[:total_gain_loss_percentage]
    @allocation_by_type = valuation[:allocation]
    @is_portfolio_gain = valuation[:is_portfolio_gain]
    @ihsg_benchmark_pct = valuation[:ihsg_benchmark_pct]
    @alpha_pct = valuation[:alpha_pct]

    @has_active_filters = active_filters_present?
  end

  def show
    @transactions = @investment.investment_transactions.order(transacted_at: :desc)
    @new_transaction = @investment.investment_transactions.build(
      transacted_at: Date.current,
      transaction_type: :buy
    )
    @gain = @investment.gain_loss
    @gain_pct = @investment.gain_loss_percentage
    @is_gain = @gain.cents >= 0
  end

  def new
    @investment = current_user.finance_investments.build(
      status: :active,
      started_at: Date.current,
      investment_type: :stock
    )
  end

  def edit; end

  def create
    @investment = current_user.finance_investments.build(investment_params)

    if @investment.save
      redirect_to user_finance_investments_path, notice: 'Investment asset was successfully created.'
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    if @investment.update(investment_params)
      redirect_to user_finance_investments_path, notice: 'Investment asset was successfully updated.'
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @investment.destroy
    redirect_to user_finance_investments_path, notice: 'Investment asset was successfully removed.'
  end

  private

  def set_investment
    @investment = current_user.finance_investments.find(params[:id])
  end

  def active_filters_present?
    params[:q].present? && params[:q].values.any?(&:present?)
  end

  def investment_params
    params.require(:finance_investment).permit(
      :name, :investment_type, :platform, :initial_amount,
      :current_value, :quantity, :average_price, :started_at, :notes, :status
    )
  end
end
