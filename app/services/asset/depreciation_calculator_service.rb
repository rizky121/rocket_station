# frozen_string_literal: true

module Asset
  class DepreciationCalculatorService
    def self.call(item)
      return Money.new(0, 'IDR') unless item.purchase_price_cents.present? && item.acquired_at.present?

      # Simple straight-line depreciation as an example
      # We assume a default useful life of 5 years (60 months)
      useful_life_months = 60
      today_months = (Date.today.year * 12) + Date.today.month
      acquired_months = (item.acquired_at.year * 12) + item.acquired_at.month

      months_elapsed = today_months - acquired_months
      months_elapsed = [months_elapsed, useful_life_months].min

      depreciation_per_month = item.purchase_price_cents / useful_life_months
      total_depreciation = depreciation_per_month * months_elapsed

      Money.new(item.purchase_price_cents - total_depreciation, 'IDR')
    end
  end
end
