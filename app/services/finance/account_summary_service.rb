# frozen_string_literal: true

module Finance
  class AccountSummaryService
    def self.summary_balances(accounts_scope)
      active_accs = accounts_scope.where(status: :active)
      total_cents = active_accs.sum { |a| a.balance.cents }
      total_net = Money.new(total_cents, 'IDR')

      bank_cents = active_accs.where(account_type: :bank).sum { |a| a.balance.cents }
      ewallet_cash_cents = active_accs.where(account_type: %i[e_wallet cash]).sum { |a| a.balance.cents }
      liquid_cents = bank_cents + ewallet_cash_cents
      credit_cents = active_accs.where(account_type: :credit_card).sum { |a| a.balance.cents }

      {
        total_net_worth: total_net,
        total_liquidity: total_net,
        banking_balance: Money.new(bank_cents, 'IDR'),
        ewallet_cash_balance: Money.new(ewallet_cash_cents, 'IDR'),
        liquid_balance: Money.new(liquid_cents, 'IDR'),
        credit_debt_balance: Money.new(credit_cents.abs, 'IDR')
      }
    end

    def self.burn_and_runway(user, liquid_balance)
      exp_cents = user.finance_records.expense
                      .where(recorded_at: 1.month.ago..Time.current).sum(:amount_cents)
      burn = Money.new(exp_cents, 'IDR')
      runway = exp_cents.positive? ? (liquid_balance.cents.to_f / exp_cents).round(1) : 0
      {
        monthly_burn_rate: burn,
        runway_months: runway
      }
    end

    def self.account_cashflows(account, user)
      inc = account.records.income.where(recorded_at: 1.month.ago..Time.current).sum(:amount_cents)
      tx_in = user.finance_records.transfer.where(
        transfer_to_account_id: account.id,
        recorded_at: 1.month.ago..Time.current
      ).sum(:amount_cents)

      exp = account.records.expense.where(recorded_at: 1.month.ago..Time.current).sum(:amount_cents)
      tx_out = account.records.transfer.where(recorded_at: 1.month.ago..Time.current).sum(:amount_cents)

      inflow = Money.new(inc + tx_in, account.currency || 'IDR')
      outflow = Money.new(exp + tx_out, account.currency || 'IDR')
      {
        monthly_inflow: inflow,
        monthly_outflow: outflow,
        monthly_net: inflow - outflow
      }
    end
  end
end
