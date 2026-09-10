# frozen_string_literal: true

module Finance
  class PortfolioValuationService
    IHSG_BENCHMARK_PCT = 6.8

    def self.call(active_investments_scope)
      new(active_investments_scope).call
    end

    def initialize(active_investments_scope)
      @investments = active_investments_scope
    end

    def call
      valuation = calculate_valuation
      allocation = calculate_allocation(valuation[:total_current_value].cents)
      benchmarks = calculate_benchmarks(valuation[:total_gain_loss], valuation[:total_gain_loss_percentage])

      valuation.merge(allocation: allocation).merge(benchmarks)
    end

    private

    def calculate_valuation
      invested_cents = @investments.sum(:initial_amount_cents)
      current_cents = @investments.sum(:current_value_cents)
      total_inv = Money.new(invested_cents)
      total_cur = Money.new(current_cents)
      gain_loss = total_cur - total_inv
      pct = invested_cents.positive? ? ((gain_loss.cents.to_f / invested_cents) * 100).round(2) : 0.0

      {
        total_invested: total_inv,
        total_current_value: total_cur,
        total_gain_loss: gain_loss,
        total_gain_loss_percentage: pct
      }
    end

    def calculate_allocation(total_cents)
      raw_grouped = @investments.unscope(:order).group(:investment_type).sum(:current_value_cents)
      items = raw_grouped.map do |type, cents|
        pct = total_cents.positive? ? ((cents.to_f / total_cents) * 100).round(1) : 0.0
        { type: type, label: type&.titleize || 'Other', amount: Money.new(cents), percentage: pct }
      end
      items.sort_by { |item| -item[:percentage] }
    end

    def calculate_benchmarks(gain_loss, gain_loss_pct)
      {
        is_portfolio_gain: gain_loss.cents >= 0,
        ihsg_benchmark_pct: IHSG_BENCHMARK_PCT,
        alpha_pct: (gain_loss_pct - IHSG_BENCHMARK_PCT).round(2)
      }
    end
  end
end
