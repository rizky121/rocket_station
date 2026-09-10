# frozen_string_literal: true

module Finance
  class ReportAggregationService
    INCOME_COLORS = {
      'salary' => '#3b82f6', 'freelance' => '#8b5cf6', 'business' => '#10b981',
      'investment_return' => '#06b6d4', 'rental' => '#f59e0b', 'bonus' => '#ec4899',
      'gift' => '#14b8a6', 'refund' => '#6366f1', 'other_income' => '#64748b'
    }.freeze

    EXPENSE_COLORS = {
      'food_beverage' => '#f97316', 'transportation' => '#10b981', 'housing' => '#f59e0b',
      'utilities' => '#06b6d4', 'healthcare' => '#ef4444', 'education' => '#8b5cf6',
      'entertainment' => '#ec4899', 'clothing' => '#a855f7', 'personal_care' => '#14b8a6',
      'insurance_premium' => '#3b82f6', 'loan_payment' => '#e11d48', 'savings_transfer' => '#10b981',
      'tax_payment' => '#d97706', 'shopping' => '#f43f5e', 'travel' => '#0ea5e9',
      'charity' => '#84cc16', 'subscription' => '#6366f1', 'other_expense' => '#64748b'
    }.freeze

    def self.period_bounds(period, ref_date)
      case period
      when 'daily'
        [ref_date.beginning_of_day, ref_date.end_of_day, ref_date.strftime('%d %B %Y')]
      when 'weekly'
        start_d = ref_date.beginning_of_week
        end_d = ref_date.end_of_week
        range_str = "(#{start_d.strftime('%d %b')} - #{end_d.strftime('%d %b')})"
        [start_d, end_d, "Week #{ref_date.cweek}, #{ref_date.year} #{range_str}"]
      when 'yearly'
        [ref_date.beginning_of_year, ref_date.end_of_year, "Year #{ref_date.year}"]
      else
        [ref_date.beginning_of_month, ref_date.end_of_month, ref_date.strftime('%B %Y')]
      end
    end

    def self.period_financials(scoped_records)
      inc_cents = scoped_records.income.sum(:amount_cents)
      exp_cents = scoped_records.expense.sum(:amount_cents)
      net_cents = inc_cents - exp_cents

      {
        total_income: Money.new(inc_cents),
        total_expense: Money.new(exp_cents),
        net_balance: Money.new(net_cents),
        savings_rate: inc_cents.positive? ? [((net_cents.to_f / inc_cents) * 100).round(1), -100.0].max : 0.0,
        income_by_category: breakdown_distribution(scoped_records.income, :income_category, INCOME_COLORS, inc_cents),
        expense_by_category: breakdown_distribution(scoped_records.expense, :expense_category, EXPENSE_COLORS,
                                                    exp_cents)
      }
    end

    def self.breakdown_distribution(records, category_col, colors, total_cents)
      items = records.group(category_col).sum(:amount_cents).map do |cat, cents|
        pct = total_cents.positive? ? ((cents.to_f / total_cents) * 100).round(1) : 0
        {
          name: cat ? cat.titleize : 'Uncategorized',
          amount: Money.new(cents),
          percentage: pct,
          color: colors[cat] || '#3b82f6'
        }
      end
      items.sort_by { |item| -item[:amount].cents }
    end

    def self.balance_sheet_snapshot(user)
      savings = Money.new(user.finance_saving_contributions.sum(:amount_cents))

      active_inv = user.finance_investments.where(status: :active)
      inv_val_cents = active_inv.sum(:current_value_cents)
      inv_init_cents = active_inv.sum(:initial_amount_cents)
      ret_cents = inv_val_cents - inv_init_cents
      ret_pct = inv_init_cents.positive? ? ((ret_cents.to_f / inv_init_cents) * 100).round(2) : 0.0

      borrowed = user.finance_loans.received.where(status: :active)
      debt = Money.new(borrowed.sum { |l| l.outstanding.cents })

      lent = user.finance_loans.given.where(status: :active)
      receivables = Money.new(lent.sum { |l| l.outstanding.cents })

      {
        total_savings_contributed: savings,
        total_investment_valuation: Money.new(inv_val_cents),
        investment_return_cents: ret_cents,
        investment_return_pct: ret_pct,
        total_debt_outstanding: debt,
        total_receivables_outstanding: receivables
      }
    end

    def self.budget_compliance(user)
      active_plans = user.finance_plannings.where(status: :active)
      on_track = 0
      over_budget = 0
      active_plans.each do |p|
        actual = p.actual_amount.cents
        planned = p.planned_amount&.cents.to_i
        if planned.positive? && actual > planned
          over_budget += 1
        else
          on_track += 1
        end
      end
      { on_track: on_track, over_budget: over_budget }
    end
  end
end
