# frozen_string_literal: true

class User::Finance::AccountsController < User::Finance::BaseController
  before_action :set_account, only: %i[show edit update destroy set_default]

  def index
    @q = current_user.finance_accounts.ransack(params[:q])
    @accounts = @q.result.order(is_default: :desc, created_at: :desc)

    summary = Finance::AccountSummaryService.summary_balances(@accounts)
    @total_net_worth = summary[:total_net_worth]
    @total_liquidity = summary[:total_liquidity]
    @banking_balance = summary[:banking_balance]
    @ewallet_cash_balance = summary[:ewallet_cash_balance]
    @liquid_balance = summary[:liquid_balance]
    @credit_debt_balance = summary[:credit_debt_balance]

    runway = Finance::AccountSummaryService.burn_and_runway(current_user, @liquid_balance)
    @monthly_burn_rate = runway[:monthly_burn_rate]
    @runway_months = runway[:runway_months]
  end

  def show
    load_recent_records
    cashflow = Finance::AccountSummaryService.account_cashflows(@account, current_user)
    @monthly_inflow = cashflow[:monthly_inflow]
    @monthly_outflow = cashflow[:monthly_outflow]
    @monthly_net = cashflow[:monthly_net]
  end

  def new
    @account = current_user.finance_accounts.build(
      currency: 'IDR',
      status: :active,
      account_type: :bank
    )
  end

  def edit; end

  def create
    @account = current_user.finance_accounts.build(account_params)

    if @account.save
      redirect_to user_finance_accounts_path, notice: 'Financial account was successfully created.'
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    if @account.update(account_params)
      redirect_to user_finance_accounts_path, notice: 'Financial account was successfully updated.'
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    if @account.records.exists?
      redirect_to user_finance_accounts_path, alert: 'Cannot delete account with existing transactions.'
    else
      @account.destroy
      redirect_to user_finance_accounts_path, notice: 'Financial account was successfully deleted.'
    end
  end

  def set_default
    @account.set_as_default!
    redirect_to user_finance_accounts_path, notice: "#{@account.name} is now your default primary account."
  end

  private

  def set_account
    @account = current_user.finance_accounts.find(params[:id])
  end

  def load_recent_records
    @q = @account.records.order(recorded_at: :desc).ransack(params[:q])
    @records = @q.result.page(params[:page]).per(15)
    @recent_records = @records
  end

  def account_params
    params.require(:finance_account).permit(
      :name, :account_type, :balance, :currency, :institution_name,
      :account_number, :color, :icon, :is_default, :notes, :status
    )
  end
end
