# frozen_string_literal: true

module Finance
  class HlvCalculatorService
    def self.call(user:, active_insurances:)
      new(user: user, active_insurances: active_insurances).call
    end

    def initialize(user:, active_insurances:)
      @user = user
      @active_insurances = active_insurances
    end

    def call
      metrics = calculate_coverage_metrics
      hlv = calculate_hlv_benchmark(metrics[:total_coverage].cents)

      metrics.merge(hlv)
    end

    private

    def calculate_coverage_metrics
      total_cov_cents = @active_insurances.sum(:coverage_amount_cents)
      total_ann_cents = @active_insurances.sum { |ins| annual_premium_cents(ins) }

      {
        total_coverage: Money.new(total_cov_cents),
        total_annual_premium: Money.new(total_ann_cents),
        upcoming_renewals: @active_insurances.where('next_payment_at >= ?', Date.current)
                                             .order(:next_payment_at).limit(3)
      }
    end

    def annual_premium_cents(ins)
      cents = ins.premium_amount&.cents.to_i
      case ins.premium_period
      when 'monthly' then cents * 12
      when 'quarterly' then cents * 4
      when 'semi_annual' then cents * 2
      else cents
      end
    end

    def calculate_hlv_benchmark(total_coverage_cents)
      annual_expense_cents = calculate_annual_expense_baseline
      coverage_multiple = if annual_expense_cents.positive?
                            (total_coverage_cents.to_f / annual_expense_cents).round(1)
                          else
                            0.0
                          end

      {
        annual_expense_baseline: Money.new(annual_expense_cents),
        recommended_10x_coverage: Money.new(annual_expense_cents * 10),
        coverage_multiple: coverage_multiple,
        is_adequate_coverage: coverage_multiple >= 10.0
      }
    end

    def calculate_annual_expense_baseline
      past_12_mo = expense_sum(1.year.ago..Time.current)
      past_12_mo.positive? ? past_12_mo : (expense_sum(1.month.ago..Time.current) * 12)
    end

    def expense_sum(time_range)
      @user.finance_records.expense.where(recorded_at: time_range).sum(:amount_cents)
    end
  end
end
