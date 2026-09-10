# frozen_string_literal: true

module Finance
  class DashboardAggregationService
    def self.call(user:, selected_month:)
      new(user: user, selected_month: selected_month).call
    end

    def initialize(user:, selected_month:)
      @user = user
      @selected_month = selected_month
      @range = @selected_month.beginning_of_month..@selected_month.end_of_month
      @period_records = @user.finance_records.where(recorded_at: @range)
    end

    def call
      totals = compute_totals
      breakdowns = compute_breakdowns(totals[:total_income], totals[:total_expense])
      sidebar = compute_sidebar_data
      reminders = compute_reminders
      mastery = calculate_mastery_progress(sidebar[:accounts], sidebar[:planning_compliance], totals)

      totals.merge(breakdowns)
            .merge(sidebar)
            .merge(upcoming_reminders: reminders, mastery_progress: mastery)
    end

    private

    def compute_totals
      inc = @period_records.income.sum(:amount_cents).to_i
      exp = @period_records.expense.sum(:amount_cents).to_i
      total_inc = Money.new(inc, 'IDR')
      total_exp = Money.new(exp, 'IDR')
      {
        total_income: total_inc,
        total_expense: total_exp,
        net_balance: Money.new(inc - exp, 'IDR'),
        expense_ratio: ratio_pct(exp, inc),
        net_ratio: ratio_pct(inc - exp, inc)
      }
    end

    def ratio_pct(num, den)
      den.positive? ? [(num * 100.0 / den).round, 100].min : 0
    end

    def compute_breakdowns(total_income, total_expense)
      {
        income_by_category: breakdown_categories(@period_records.income, :income_category, total_income.cents),
        expense_by_category: breakdown_categories(@period_records.expense, :expense_category, total_expense.cents)
      }
    end

    def breakdown_categories(scope, column, total_cents)
      scope.group(column).sum(:amount_cents).sort_by { |_, v| -v.to_i }.first(6).map do |cat, cents|
        { key: cat.to_s, label: cat.to_s.titleize, amount: Money.new(cents.to_i, 'IDR'),
          percent: ratio_pct(cents.to_i, total_cents) }
      end
    end

    def compute_sidebar_data
      accounts = @user.finance_accounts.active.order(name: :asc).includes(:records).limit(6)
      investments = @user.finance_investments.active.order(current_value_cents: :desc).limit(3)
      total_inv = Money.new(@user.finance_investments.active.sum(:current_value_cents).to_i)
      loans = @user.finance_loans.active.order(due_at: :asc).limit(3)
      total_loan = Money.new(@user.finance_loans.active.sum { |l| l.outstanding.cents })

      {
        accounts: accounts,
        investments: investments,
        total_investment_value: total_inv,
        loans: loans,
        total_loan_outstanding: total_loan,
        planning_compliance: compliance_items
      }
    end

    def compliance_items
      plans = @user.finance_plannings.active
                   .where('starts_at <= ? AND ends_at >= ?', @range.max, @range.min).limit(4)
      plans.map do |p|
        act = @period_records.expense.where(expense_category: p.expense_category).sum(:amount_cents).to_i
        plan_cents = p.planned_amount_cents.to_i
        { name: p.name, planned: Money.new(plan_cents, 'IDR'), actual: Money.new(act, 'IDR'),
          progress: ratio_pct(act, plan_cents), over_budget: act > plan_cents }
      end
    end

    def compute_reminders
      reminders = insurance_reminders + loan_reminders + tax_reminders
      reminders.sort_by { |r| r[:due_date] }.first(4)
    end

    def insurance_reminders
      @user.finance_insurances.active.where('next_payment_at >= ?', Date.current)
           .order(:next_payment_at).limit(2).map do |i|
        { title: "#{i.provider} - #{i.name}", subtitle: 'Insurance Premium',
          due_date: i.next_payment_at, amount: i.premium_amount, icon: 'verified_user' }
      end
    end

    def loan_reminders
      @user.finance_loans.active.where('due_at >= ?', Date.current).order(:due_at).limit(2).map do |l|
        { title: "#{l.counterparty_name} (#{l.loan_direction&.titleize})", subtitle: 'Loan Installment',
          due_date: l.due_at, amount: l.outstanding, icon: 'payments' }
      end
    end

    def tax_reminders
      @user.finance_taxes.where('due_at >= ?', Date.current).order(:due_at).limit(2).map do |t|
        { title: "Tax Year #{t.tax_year} (#{t.tax_type&.upcase})", subtitle: 'Tax Filing Due',
          due_date: t.due_at, amount: t.tax_amount, icon: 'account_balance_wallet' }
      end
    end

    def calculate_mastery_progress(accounts, compliance, totals)
      active_cnt = (accounts.any? ? 20 : 0) + (compliance.any? ? 20 : 0)
      has_recs = (totals[:total_income].cents + totals[:total_expense].cents).positive? ? 20 : 0
      40 + active_cnt + has_recs
    end
  end
end
