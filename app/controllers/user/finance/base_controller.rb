# frozen_string_literal: true

class User::Finance::BaseController < User::BaseController
  layout 'user_layout'
  helper User::Finance::FinanceHelper
  helper_method :finance_amounts_masked?

  before_action :set_active_accounts

  def finance_amounts_masked?
    !session[:finance_mask_amounts].nil? && session[:finance_mask_amounts]
  end

  private

  def set_active_accounts
    @active_accounts = current_user.finance_accounts.active.order(:name) if user_signed_in?
  end
end
