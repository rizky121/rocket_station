# frozen_string_literal: true

class User::Finance::AccountsController < User::Finance::BaseController
  before_action :set_account, only: %i[show edit update destroy]

  def index
    @accounts = current_user.finance_accounts
                            .includes(:records)
                            .order(is_default: :desc, name: :asc)
  end

  def show
    @recent_records = @account.records.order(recorded_at: :desc).limit(5)
  end

  def new
    @account = current_user.finance_accounts.new
  end

  def edit; end

  def create
    @account = current_user.finance_accounts.new(account_params)

    if @account.save
      redirect_to user_finance_accounts_path, notice: 'Account was successfully created.'
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    if @account.update(account_params)
      redirect_to user_finance_accounts_path, notice: 'Account was successfully updated.'
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @account.destroy
    redirect_to user_finance_accounts_path, notice: 'Account was successfully deleted.'
  end

  private

  def set_account
    @account = current_user.finance_accounts.find(params[:id])
  end

  def account_params
    params.require(:finance_account).permit(
      :name, :account_type, :initial_balance, :currency,
      :notes, :is_default, :color, :icon, :status
    )
  end
end
